import 'package:flutter/material.dart';

/// Label hak cipta kecil di pojok kiri bawah SETIAP layar aplikasi.
///
/// Dipasang sekali lewat `MaterialApp.router(builder:)`, jadi berlaku untuk
/// semua rute (splash, login, dashboard user/admin, dialog) tanpa perlu
/// menambahkannya satu per satu. Label ini tidak menerima sentuhan
/// ([IgnorePointer]) sehingga tidak pernah menghalangi tombol di bawahnya,
/// dan disembunyikan dari pembaca layar agar tidak dibacakan di tiap layar.
///
/// Di layout HP (lebar < [mobileBreakpoint]) sebuah pita setinggi [bandHeight]
/// (ditambah inset sistem) disisihkan di dasar layar dengan mengecilkan area
/// isi, sehingga label tidak pernah menimpa teks/tombol apa pun. Pita itu
/// dimatikan saat keyboard terbuka.
class CopyrightOverlay extends StatelessWidget {
  final Widget child;

  const CopyrightOverlay({super.key, required this.child});

  /// Lebar layar di bawah ini memakai layout HP (sama dengan breakpoint layar login).
  static const double mobileBreakpoint = 1150;

  /// Tinggi pita bawah yang disisihkan untuk label di layout HP.
  static const double bandHeight = 22;

  /// Teks label; tahun mengikuti tahun berjalan.
  static String label([DateTime? now]) =>
      '© ${(now ?? DateTime.now()).year} CEMTrack';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    // Inset bawah (mis. indikator home iPhone) supaya label tetap berada di
    // atas area sistem, sejajar dengan isi bar navigasi bawah.
    final media = MediaQuery.of(context);
    final bottomInset = media.viewPadding.bottom;
    final reserveBand =
        media.size.width < mobileBreakpoint && media.viewInsets.bottom == 0;

    // Pita disisihkan SECARA FISIK (bukan sekadar MediaQuery.padding): layar
    // yang punya padding sendiri (mis. ListView Pengaturan) mengabaikan
    // MediaQuery sehingga isinya menembus label. Inset sistem ikut masuk ke
    // pita, jadi isi di atasnya melihat padding bawah 0.
    Widget content = child;
    if (reserveBand) {
      content = Column(
        children: [
          Expanded(
            child: MediaQuery(
              data: media.copyWith(
                padding: media.padding.copyWith(bottom: 0),
                viewPadding: media.viewPadding.copyWith(bottom: 0),
              ),
              child: child,
            ),
          ),
          ColoredBox(
            color: theme.scaffoldBackgroundColor,
            child: SizedBox(
              width: double.infinity,
              height: bandHeight + bottomInset,
            ),
          ),
        ],
      );
    }

    return Stack(
      textDirection: TextDirection.ltr,
      children: [
        Positioned.fill(child: content),
        Positioned(
          left: 12,
          bottom: bottomInset + 4,
          child: IgnorePointer(
            child: ExcludeSemantics(
              child: Text(
                label(),
                textDirection: TextDirection.ltr,
                style:
                    (theme.textTheme.bodySmall ?? const TextStyle()).copyWith(
                  fontSize: 11,
                  decoration: TextDecoration.none,
                  fontWeight: FontWeight.w500,
                  color: isDark ? Colors.white54 : Colors.black45,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
