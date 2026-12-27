<?php

use App\Http\Middleware\AdminMiddleware;
use App\Http\Middleware\EnforceMaintenance;
use App\Http\Middleware\RecordAdminAction;
use App\Http\Middleware\SecurityHeaders;
use App\Http\Middleware\SuperAdminMiddleware;
use Illuminate\Foundation\Application;
use Illuminate\Foundation\Configuration\Exceptions;
use Illuminate\Foundation\Configuration\Middleware;
use Illuminate\Http\Request;
use Illuminate\Routing\Middleware\SubstituteBindings;

return Application::configure(basePath: dirname(__DIR__))
    ->withRouting(
        web: __DIR__.'/../routes/web.php',
        api: __DIR__.'/../routes/api.php',
        commands: __DIR__.'/../routes/console.php',
        health: '/up',
    )
    ->withMiddleware(function (Middleware $middleware): void {
        // API tidak boleh diarahkan ke halaman login web. Nilai null membuat
        // middleware auth melempar AuthenticationException yang kemudian
        // dirender sebagai JSON 401 oleh aturan withExceptions di bawah.
        $middleware->redirectGuestsTo(
            fn (Request $request): ?string => $request->is('api/*') ? null : '/',
        );

        $middleware->alias([
            'admin' => AdminMiddleware::class,
            'superadmin' => SuperAdminMiddleware::class,
            'audit' => RecordAdminAction::class,
        ]);

        // Mode maintenance: tolak API untuk non-admin (lihat kelasnya).
        $middleware->api(prepend: [EnforceMaintenance::class]);

        // Header keamanan untuk semua respons (lihat kelasnya).
        $middleware->append(SecurityHeaders::class);

        // Otorisasi peran HARUS berjalan sebelum route-model binding. Tanpa ini,
        // POST /api/admin/vehicles/{vehicle} dijawab 404 untuk ID yang tidak ada
        // dan 403 untuk ID yang ada - user biasa bisa memetakan ID kendaraan
        // (CWE-200/CWE-639) alih-alih selalu mendapat 403.
        $middleware->prependToPriorityList(before: SubstituteBindings::class, prepend: AdminMiddleware::class);
        $middleware->prependToPriorityList(before: SubstituteBindings::class, prepend: SuperAdminMiddleware::class);

        // Nginx cemtrack.id memproxy /api ke Laravel lewat loopback
        // (127.0.0.1), sehingga tanpa ini $request->ip() selalu terbaca
        // 127.0.0.1 untuk semua request lewat web, bukan IP asli klien.
        // Hanya percaya loopback (proxy internal kita sendiri), bukan
        // proxy sembarang.
        $middleware->trustProxies(
            at: ['127.0.0.1'],
            headers: Request::HEADER_X_FORWARDED_FOR
                | Request::HEADER_X_FORWARDED_HOST
                | Request::HEADER_X_FORWARDED_PORT
                | Request::HEADER_X_FORWARDED_PROTO,
        );
    })
    ->withExceptions(function (Exceptions $exceptions): void {
        // Endpoint API harus selalu merespons JSON, termasuk ketika klien
        // tidak mengirim header Accept. Tanpa aturan ini, middleware auth
        // mencoba redirect ke route web `login` yang memang tidak tersedia
        // dan mengubah kondisi tidak terautentikasi dari 401 menjadi 500.
        $exceptions->shouldRenderJsonWhen(
            fn (Request $request, Throwable $exception): bool => $request->is('api/*') || $request->expectsJson(),
        );
    })->create();
