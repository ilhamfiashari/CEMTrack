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
              child: ValueListenableBuilder<int>(
                valueListenable: _narrowMenus,
                builder: (context, narrow, _) => Text(
                  narrow > 0 ? label().split(' CEMTrack').first : label(),
                  textDirection: TextDirection.ltr,
                  style: (theme.textTheme.bodySmall ?? const TextStyle())
                      .copyWith(
                    fontSize: 11,
                    decoration: TextDecoration.none,
                    fontWeight: FontWeight.w500,
                    color: isDark ? Colors.white54 : Colors.black45,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Jumlah menu samping yang sedang diciutkan di layar.
final _narrowMenus = ValueNotifier<int>(0);

/// Selama widget ini terpasang, label hak cipta tampil pendek ("© 2026")
/// supaya tidak keluar dari menu samping yang diciutkan.
class ShortCopyright extends StatefulWidget {
  final Widget child;

  const ShortCopyright({super.key, required this.child});

  @override
  State<ShortCopyright> createState() => _ShortCopyrightState();
}

class _ShortCopyrightState extends State<ShortCopyright> {
  @override
  void initState() {
    super.initState();
    _change(1);
  }

  @override
  void dispose() {
    _change(-1);
    super.dispose();
  }

  // Setelah frame: label berada di atas pohon yang sedang dibangun.
  void _change(int by) => WidgetsBinding.instance.addPostFrameCallback(
        (_) => _narrowMenus.value += by,
      );

  @override
  Widget build(BuildContext context) => widget.child;
}
