import '../../imports.dart';

/// Button that lies on a map: solid surface with a line, no shadow, so it
/// stays readable over any tile.
class AppMapButton extends StatelessWidget {
  const AppMapButton({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return _MapSurface(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          child: Text(
            label,
            style: TextStyle(
              color: p.ink,
              fontSize: 13,
              height: 1.35,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

/// Zoom in and out. The maps ignore gestures so that scrolling the page does
/// not move them, which makes these the only way to zoom.
class AppMapZoom extends StatelessWidget {
  const AppMapZoom({super.key, required this.onIn, required this.onOut});

  final VoidCallback onIn;
  final VoidCallback onOut;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final l10n = AppLocalizations.of(context)!;
    Widget button(IconData icon, String tooltip, VoidCallback onTap) =>
        SizedBox.square(
          dimension: 44,
          child: IconButton(
            tooltip: tooltip,
            padding: EdgeInsets.zero,
            onPressed: onTap,
            icon: Icon(icon, size: 20, color: p.ink),
          ),
        );
    return _MapSurface(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          button(AppIcons.plus, l10n.overviewZoomIn, onIn),
          const SizedBox(width: 44, child: Divider()),
          button(AppIcons.minus, l10n.overviewZoomOut, onOut),
        ],
      ),
    );
  }
}

/// The same as an icon, for maps with little room. [label] is its tooltip.
class AppMapIconButton extends StatelessWidget {
  const AppMapIconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => _MapSurface(
    child: SizedBox.square(
      dimension: 44,
      child: IconButton(
        tooltip: label,
        padding: EdgeInsets.zero,
        onPressed: onTap,
        icon: Icon(icon, size: 21, color: AppPalette.of(context).ink),
      ),
    ),
  );
}

class _MapSurface extends StatelessWidget {
  const _MapSurface({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Material(
      color: p.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppPalette.controlRadius),
        side: BorderSide(color: p.lineStrong),
      ),
      child: child,
    );
  }
}
