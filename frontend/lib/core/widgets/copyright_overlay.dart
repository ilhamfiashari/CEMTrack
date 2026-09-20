import 'package:flutter/material.dart';

/// Label hak cipta kecil di pojok kiri bawah layar desktop/web.
///
/// Dipasang sekali lewat `MaterialApp.router(builder:)`, jadi berlaku untuk
/// semua rute tanpa perlu menambahkannya satu per satu. Label ini tidak
/// menerima sentuhan ([IgnorePointer]) sehingga tidak pernah menghalangi
/// tombol di bawahnya, dan disembunyikan dari pembaca layar.
///
/// Di layout HP (lebar < [mobileBreakpoint]) label TIDAK ditampilkan di
/// layar mana pun karena mengganggu isi; halaman login HP menampilkannya
/// sendiri lewat [label].
class CopyrightOverlay extends StatelessWidget {
  final Widget child;

  const CopyrightOverlay({super.key, required this.child});

  /// Lebar layar di bawah ini memakai layout HP (sama dengan breakpoint layar login).
  static const double mobileBreakpoint = 1150;

  /// Teks label; tahun mengikuti tahun berjalan.
  static String label([DateTime? now]) =>
      '© ${(now ?? DateTime.now()).year} CEMTrack';

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    if (media.size.width < mobileBreakpoint) return child;

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    // Inset bawah supaya label tetap berada di atas area sistem.
    final bottomInset = media.viewPadding.bottom;

    return Stack(
      textDirection: TextDirection.ltr,
      children: [
        Positioned.fill(child: child),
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
