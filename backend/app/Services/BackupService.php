<?php

namespace App\Services;

use App\Models\DataBackup;
use App\Models\User;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\File;
use Illuminate\Support\Str;
use RuntimeException;
use Symfony\Component\Process\Exception\ProcessFailedException;
use Symfony\Component\Process\Process;
use ZipArchive;

/**
 * "Backup Data" (Pengaturan > Data Aplikasi). Membuat dan memulihkan arsip
 * zip berisi dump database + folder upload publik, disimpan di disk privat
 * 'local' (storage/app/private/backups) - TIDAK PERNAH di disk 'public',
 * karena isinya termasuk hash password, secret TOTP terenkripsi, dan seluruh
 * data pengguna.
 *
 * restore() HANYA menerima DataBackup yang sudah ada di riwayat (dibuat oleh
 * create() milik sistem sendiri) - bukan file upload bebas dari komputer
 * admin. Upload-lalu-restore berarti memberi siapa pun yang pegang akun
 * superadmin kemampuan menjalankan SQL apa saja terhadap database produksi;
 * itu di luar yang dibangun di sini meski mockup awal menunjukkan drag&drop
 * upload - lihat ringkasan ke user.
 */
class BackupService
{
    /** Direktori di disk 'public' yang ikut di-backup - sama dengan whitelist MediaController. */
    private const UPLOAD_DIRECTORIES = ['users', 'vehicles', 'branding', 'bug-reports'];

    public function __construct(
        private readonly ActivityLogService $activityLogs,
    ) {}

    public function create(array $includes, User $user, string $type = DataBackup::TYPE_MANUAL): DataBackup
    {
        $includes = array_values(array_intersect($includes, DataBackup::SUPPORTED_INCLUDES));
        if (empty($includes)) {
            throw new RuntimeException('Minimal satu jenis data harus dipilih.');
        }

        // Dump database MySQL/Postgres bisa makan waktu untuk database yang
        // besar - permintaan HTTP lain tidak terpengaruh (PHP-FPM per-request),
        // ini hanya mencegah proses ini sendiri kena limit default.
        set_time_limit(300);

        $filename = 'cemtrack_backup_'.now()->format('Ymd_His').'_'.Str::random(6).'.zip';
        $backupsDir = storage_path('app/private/backups');
        File::ensureDirectoryExists($backupsDir, 0700);
        $zipPath = $backupsDir.'/'.$filename;

        $tmpDir = storage_path('app/private/tmp_backup_'.Str::random(12));
        File::ensureDirectoryExists($tmpDir, 0700);

        try {
            $zip = new ZipArchive();
            if ($zip->open($zipPath, ZipArchive::CREATE | ZipArchive::OVERWRITE) !== true) {
                throw new RuntimeException('Gagal membuat file zip backup.');
            }

            $zip->addFromString('manifest.json', json_encode([
                'created_at' => now()->toIso8601String(),
                'includes' => $includes,
                'db_driver' => DB::connection()->getDriverName(),
                'type' => $type,
            ], JSON_PRETTY_PRINT));

            if (in_array(DataBackup::INCLUDE_DATABASE, $includes, true)) {
                $dumpPath = $this->dumpDatabase($tmpDir);
                $zip->addFile($dumpPath, 'database/'.basename($dumpPath));
            }

            if (in_array(DataBackup::INCLUDE_UPLOADS, $includes, true)) {
                $this->addUploadsToZip($zip);
            }

            $zip->close();

            $backup = DataBackup::create([
                'filename' => $filename,
                'size_bytes' => filesize($zipPath) ?: 0,
                'includes' => $includes,
                'type' => $type,
                'status' => DataBackup::STATUS_SUCCESS,
                'created_by' => $user->id,
            ]);

            $this->activityLogs->record(
                $user,
                \App\Models\ActivityLog::TYPE_BACKUP_CREATE,
                $type === DataBackup::TYPE_AUTO_BEFORE_RESTORE
                    ? 'Backup otomatis sebelum pemulihan data dibuat'
                    : 'Membuat backup data baru',
            );

            return $backup;
        } catch (\Throwable $e) {
            if (File::exists($zipPath)) {
                File::delete($zipPath);
            }

            DataBackup::create([
                'filename' => $filename,
                'size_bytes' => 0,
                'includes' => $includes,
                'type' => $type,
                'status' => DataBackup::STATUS_FAILED,
                // Tanpa getMessage(): isinya bisa memuat perintah, path, dan
                // host database. Rinciannya dicatat controller lewat report().
                'failure_reason' => 'Proses backup gagal ('.class_basename($e).'). Lihat log server.',
                'created_by' => $user->id,
            ]);

            throw $e;
        } finally {
            File::deleteDirectory($tmpDir);
        }
    }

    /**
     * Memulihkan database + (opsional) folder upload dari backup yang SUDAH
     * ADA di riwayat. Dipanggil controller HANYA setelah kode konfirmasi
     * sekali-pakai cocok (lihat AdminBackupController::restore()).
     */
    public function restore(DataBackup $backup, User $user): void
    {
        if ($backup->status !== DataBackup::STATUS_SUCCESS) {
            throw new RuntimeException('Backup ini gagal dibuat dan tidak bisa dipulihkan.');
        }

        $zipPath = storage_path('app/private/'.$backup->diskPath());
        if (! File::exists($zipPath)) {
            throw new RuntimeException('File backup tidak ditemukan di server.');
        }

        set_time_limit(300);

        // Pengaman: backup kondisi SAAT INI dulu sebelum menimpa apa pun,
        // supaya restore yang salah pilih masih bisa dibatalkan.
        $this->create([DataBackup::INCLUDE_DATABASE, DataBackup::INCLUDE_UPLOADS], $user, DataBackup::TYPE_AUTO_BEFORE_RESTORE);

        $tmpDir = storage_path('app/private/tmp_restore_'.Str::random(12));
        File::ensureDirectoryExists($tmpDir, 0700);

        try {
            $zip = new ZipArchive();
            if ($zip->open($zipPath) !== true) {
                throw new RuntimeException('Gagal membuka file backup.');
            }

            // Pengaman zip-slip: tolak entry apa pun yang mencoba keluar dari
            // direktori ekstraksi sebelum memanggil extractTo().
            for ($i = 0; $i < $zip->numFiles; $i++) {
                $name = $zip->getNameIndex($i);
                if ($name === false) {
                    continue;
                }
                if (Str::contains($name, '..') || Str::startsWith($name, '/')) {
                    $zip->close();
                    throw new RuntimeException('File backup berisi path yang tidak valid.');
                }
            }

            $zip->extractTo($tmpDir);
            $zip->close();

            $includes = $backup->includes ?? [];

            if (in_array(DataBackup::INCLUDE_DATABASE, $includes, true)) {
                $this->restoreDatabase($tmpDir);
            }

            if (in_array(DataBackup::INCLUDE_UPLOADS, $includes, true)) {
                $this->restoreUploads($tmpDir);
            }

            $this->activityLogs->record(
                $user,
                \App\Models\ActivityLog::TYPE_BACKUP_RESTORE,
                "Memulihkan data dari backup {$backup->filename}",
            );
        } finally {
            File::deleteDirectory($tmpDir);
        }
    }

    private function dumpDatabase(string $tmpDir): string
    {
        $connection = DB::connection();
        $driver = $connection->getDriverName();
        $config = $connection->getConfig();

        if ($driver === 'sqlite') {
            $source = $config['database'];
            $dest = $tmpDir.'/database.sqlite';
            if (! is_file($source)) {
                throw new RuntimeException('File database sqlite tidak ditemukan.');
            }
            File::copy($source, $dest);

            return $dest;
        }

        if ($driver === 'mysql') {
            return $this->dumpMysql($config, $tmpDir);
        }

        if ($driver === 'pgsql') {
            return $this->dumpPostgres($config, $tmpDir);
        }

        throw new RuntimeException("Driver database '{$driver}' belum didukung untuk backup.");
    }

    private function dumpMysql(array $config, string $tmpDir): string
    {
        // Kredensial lewat --defaults-extra-file (file sementara izin 600),
        // BUKAN argumen CLI - argumen proses bisa dibaca user lain lewat
        // `ps aux` di server yang sama.
        $defaultsFile = $tmpDir.'/.my.cnf';
        $this->writeClientDefaults($defaultsFile, $config);

        $dest = $tmpDir.'/dump.sql';
        $arguments = [
            'mysqldump',
            '--defaults-extra-file='.$defaultsFile,
            '--single-transaction',
            '--no-tablespaces',
            '--routines',
        ];

        // Tanpa ini, dump MySQL berisi `SET @@GLOBAL.GTID_PURGED=...` yang gagal
        // dijalankan ulang di server yang sama (GTID itu sudah tereksekusi) -
        // dump ini untuk restore logis, bukan setup replication. Opsi ini HANYA
        // dikenal klien MySQL: klien MariaDB (mariadb-dump/mysqldump di image
        // produksi) menolaknya dengan "unknown variable" sehingga backup gagal.
        if (! $this->dumpClientIsMariaDb()) {
            $arguments[] = '--set-gtid-purged=OFF';
        }

        // data_backups SENGAJA tidak ikut di-dump/di-restore: tabel ini
        // mencatat riwayat backup (termasuk baris "auto_before_restore"
        // yang baru ditulis detik sebelum restore ini jalan). Kalau ikut
        // ditimpa, restore akan menghapus jejak dirinya sendiri dari
        // "Riwayat Backup" - admin jadi tidak bisa lagi menemukan backup
        // pengaman itu lewat UI persis saat paling butuh.
        $arguments[] = '--ignore-table='.$config['database'].'.data_backups';
        $arguments[] = $config['database'];

        $process = new Process($arguments);
        $process->setTimeout(280);
        $process->run(function ($type, $buffer) use ($dest) {
            if ($type === Process::OUT) {
                file_put_contents($dest, $buffer, FILE_APPEND);
            }
        });

        if (! $process->isSuccessful()) {
            throw new ProcessFailedException($process);
        }

        return $dest;
    }

    /**
     * Tulis file opsi klien (izin 600) berisi kredensial untuk mysqldump/mysql.
     *
     * Klien MariaDB 11.4+ MEWAJIBKAN TLS secara bawaan; database di jaringan
     * Docker internal tidak menyediakan TLS, sehingga koneksi gagal dengan
     * "SSL is required, but the server does not support it". `skip-ssl` hanya
     * dipasang untuk klien MariaDB (opsinya tidak sama di klien MySQL); koneksi
     * aplikasi sendiri (PDO) ke database yang sama juga tanpa TLS.
     */
    private function writeClientDefaults(string $path, array $config): void
    {
        $contents = sprintf(
            "[client]\nuser=%s\npassword=%s\nhost=%s\nport=%s\n",
            $config['username'] ?? '',
            $config['password'] ?? '',
            $config['host'] ?? '127.0.0.1',
            $config['port'] ?? 3306,
        );

        if ($this->dumpClientIsMariaDb()) {
            $contents .= "skip-ssl\n";
        }

        // Berkas dibuat kosong dan dikunci DULU, baru diisi. Urutan sebaliknya
        // menyisakan jeda saat password database terbaca user lain (CWE-732).
        if (! touch($path) || ! chmod($path, 0600) || file_put_contents($path, $contents) === false) {
            throw new RuntimeException('Gagal menulis berkas kredensial sementara.');
        }
    }

    /**
     * True bila `mysqldump` yang terpasang adalah klien MariaDB (keluaran
     * `--version` memuat "MariaDB"). Dicache per proses; gagal mendeteksi =
     * dianggap MySQL (perilaku lama).
     */
    protected function dumpClientIsMariaDb(): bool
    {
        static $isMariaDb = null;

        if ($isMariaDb === null) {
            $process = new Process(['mysqldump', '--version']);
            $process->setTimeout(10);
            $process->run();
            $isMariaDb = $process->isSuccessful() && stripos($process->getOutput(), 'mariadb') !== false;
        }

        return $isMariaDb;
    }

    private function dumpPostgres(array $config, string $tmpDir): string
    {
        $dest = $tmpDir.'/dump.sql';
        $process = new Process([
            'pg_dump',
            '--host='.($config['host'] ?? '127.0.0.1'),
            '--port='.($config['port'] ?? 5432),
            '--username='.($config['username'] ?? ''),
            '--no-password',
            '--format=plain',
            // Lihat komentar --ignore-table pada dumpMysql() - alasan sama.
            '--exclude-table=data_backups',
            $config['database'],
        ], null, ['PGPASSWORD' => $config['password'] ?? '']);
        $process->setTimeout(280);
        $process->run(function ($type, $buffer) use ($dest) {
            if ($type === Process::OUT) {
                file_put_contents($dest, $buffer, FILE_APPEND);
            }
        });

        if (! $process->isSuccessful()) {
            throw new ProcessFailedException($process);
        }

        return $dest;
    }

    private function restoreDatabase(string $extractedDir): void
    {
        $connection = DB::connection();
        $driver = $connection->getDriverName();
        $config = $connection->getConfig();

        if ($driver === 'sqlite') {
            $source = $extractedDir.'/database/database.sqlite';
            if (! is_file($source)) {
                throw new RuntimeException('Backup ini tidak berisi dump sqlite.');
            }

            // sqlite tidak punya setara --ignore-table (satu file ditimpa
            // mentah-mentah) - simpan dulu baris data_backups yang HIDUP
            // SAAT INI (termasuk backup "auto_before_restore" yang baru
            // dibuat) supaya bisa ditulis balik setelah file-nya ditimpa.
            // Lihat komentar --ignore-table di dumpMysql() untuk alasannya.
            $currentBackupRows = DB::table('data_backups')->get()->map(fn ($row) => (array) $row)->all();

            DB::disconnect();
            File::copy($source, $config['database']);

            if (! empty($currentBackupRows)) {
                DB::table('data_backups')->truncate();
                DB::table('data_backups')->insert($currentBackupRows);
            }

            return;
        }

        $sqlFile = $extractedDir.'/database/dump.sql';
        if (! is_file($sqlFile)) {
            throw new RuntimeException('Backup ini tidak berisi dump SQL.');
        }

        if ($driver === 'mysql') {
            $defaultsFile = $extractedDir.'/.my.cnf';
            $this->writeClientDefaults($defaultsFile, $config);

            $process = new Process([
                'mysql',
                '--defaults-extra-file='.$defaultsFile,
                $config['database'],
            ]);
            // setInput() dengan resource file pernah macet tanpa error sampai
            // timeout (deadlock pipa stdin/stdout klasik pada proses anak) -
            // memuat isinya ke memori sekaligus jauh lebih andal untuk ukuran
            // dump proyek ini.
            $process->setInput(file_get_contents($sqlFile));
            $process->setTimeout(280);
            $process->run();

            if (! $process->isSuccessful()) {
                throw new ProcessFailedException($process);
            }

            return;
        }

        if ($driver === 'pgsql') {
            $process = new Process([
                'psql',
                '--host='.($config['host'] ?? '127.0.0.1'),
                '--port='.($config['port'] ?? 5432),
                '--username='.($config['username'] ?? ''),
                '--no-password',
                $config['database'],
            ], null, ['PGPASSWORD' => $config['password'] ?? '']);
            $process->setInput(file_get_contents($sqlFile));
            $process->setTimeout(280);
            $process->run();

            if (! $process->isSuccessful()) {
                throw new ProcessFailedException($process);
            }

            return;
        }

        throw new RuntimeException("Driver database '{$driver}' belum didukung untuk pemulihan.");
    }

    private function addUploadsToZip(ZipArchive $zip): void
    {
        $publicRoot = storage_path('app/public');

        foreach (self::UPLOAD_DIRECTORIES as $dir) {
            $path = $publicRoot.'/'.$dir;
            if (! is_dir($path)) {
                continue;
            }

            $files = new \RecursiveIteratorIterator(
                new \RecursiveDirectoryIterator($path, \FilesystemIterator::SKIP_DOTS)
            );

            foreach ($files as $file) {
                if ($file->isDir()) {
                    continue;
                }
                $relative = 'uploads/'.$dir.'/'.substr($file->getPathname(), strlen($path) + 1);
                $zip->addFile($file->getPathname(), $relative);
            }
        }
    }

    private function restoreUploads(string $extractedDir): void
    {
        $uploadsDir = $extractedDir.'/uploads';
        if (! is_dir($uploadsDir)) {
            return;
        }

        $publicRoot = storage_path('app/public');

        foreach (self::UPLOAD_DIRECTORIES as $dir) {
            $source = $uploadsDir.'/'.$dir;
            if (! is_dir($source)) {
                continue;
            }
            File::ensureDirectoryExists($publicRoot.'/'.$dir);
            File::copyDirectory($source, $publicRoot.'/'.$dir);
        }
    }
}
