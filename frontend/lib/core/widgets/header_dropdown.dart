import 'package:smart_emission_tracker/imports.dart';

/// Trigger yang membuka panel dropdown ter-anchor tepat di bawah dirinya
/// (layar lebar) atau bottom sheet (layar sempit), dengan isi yang identik -
/// dipakai oleh lonceng notifikasi & avatar profil di header.
///
/// Tidak ada pola dropdown/popover anchored lain di codebase ini, jadi
/// dibangun langsung dari primitive Flutter (CompositedTransformTarget /
/// Follower + OverlayEntry) tanpa dependency baru.
class HeaderDropdownTrigger extends StatefulWidget {
  final WidgetBuilder childBuilder;
  final Widget Function(BuildContext context, VoidCallback close) panelBuilder;
  final double panelWidth;
  final double mobileBreakpoint;

  const HeaderDropdownTrigger({
    super.key,
    required this.childBuilder,
    required this.panelBuilder,
    this.panelWidth = 340,
    this.mobileBreakpoint = 760,
  });

  @override
  State<HeaderDropdownTrigger> createState() => _HeaderDropdownTriggerState();
}

class _HeaderDropdownTriggerState extends State<HeaderDropdownTrigger> {
  final LayerLink _link = LayerLink();
  OverlayEntry? _entry;

  void _close() {
    _entry?.remove();
    _entry = null;
  }

  @override
  void dispose() {
    _close();
    super.dispose();
  }

  void _toggle() {
    if (_entry != null) {
      _close();
      return;
    }
    final isMobile = MediaQuery.sizeOf(context).width < widget.mobileBreakpoint;
    if (isMobile) {
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor:
            ThemeCubit.isDarkActive ? const Color(0xFF14162A) : Colors.white,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder: (sheetContext) => SafeArea(
          child: widget.panelBuilder(
            sheetContext,
            () => Navigator.of(sheetContext).pop(),
          ),
        ),
      );
      return;
    }

    final overlay = Overlay.of(context);
    _entry = OverlayEntry(
      builder: (overlayContext) => Stack(
        children: [
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: _close,
            ),
          ),
          CompositedTransformFollower(
            link: _link,
            showWhenUnlinked: false,
            targetAnchor: Alignment.bottomRight,
            followerAnchor: Alignment.topRight,
            offset: const Offset(0, 8),
            child: Material(
              color: Colors.transparent,
              child: SizedBox(
                width: widget.panelWidth,
                child: widget.panelBuilder(overlayContext, _close),
              ),
            ),
          ),
        ],
      ),
    );
    overlay.insert(_entry!);
  }

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _link,
      child: GestureDetector(
        onTap: _toggle,
        behavior: HitTestBehavior.opaque,
        child: widget.childBuilder(context),
      ),
    );
  }
}

/// Bungkus visual seragam untuk isi panel dropdown (kartu putih/gelap
/// membulat dengan shadow), dipakai notifikasi & profil supaya terlihat
/// sebagai satu keluarga komponen.
class HeaderDropdownPanel extends StatelessWidget {
  final Widget child;

  /// Batas tinggi panel sebelum kontennya perlu scroll sendiri - default
  /// 480 cocok untuk panel berisi daftar (notifikasi, dst.) yang memang
  /// wajar discroll kalau isinya banyak. Panel dengan isi TETAP (mis. chip
  /// profil - avatar, tombol, menu singkat) sebaiknya diberi nilai lebih
  /// besar (atau [double.infinity]) supaya tidak pernah kepotong/scroll
  /// sama sekali, karena isinya memang dimaksudkan selalu tampil utuh.
  final double maxHeight;

  const HeaderDropdownPanel({
    super.key,
    required this.child,
    this.maxHeight = 480,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeCubit.isDarkActive;
    return Container(
      margin: const EdgeInsets.all(4),
      constraints: BoxConstraints(maxHeight: maxHeight),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF14162A) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? Colors.white12 : const Color(0xFFE4EAF3),
        ),
        boxShadow: const [
          BoxShadow(
              color: Colors.black26, blurRadius: 24, offset: Offset(0, 10)),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }
}
