import '../../imports.dart';

/// A page of its own beside the main tabs: title bar, one column of limited
/// width, and an optional bar with the actions at the foot.
class AppPage extends StatelessWidget {
  const AppPage({
    super.key,
    required this.title,
    this.actions,
    this.onBack,
    this.footer = const [],
    this.navigation,
    this.maxWidth = 760,
    required this.child,
  });

  final String title;
  final List<Widget>? actions;

  /// Leaves the route when null.
  final VoidCallback? onBack;

  /// Buttons at the foot, the main one last.
  final List<Widget> footer;

  /// Bottom bar, on phones and tablets only.
  final Widget? navigation;
  final double maxWidth;

  /// Scrolls by itself.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    // Short content starts at the top, where the eye looks first.
    Widget column(Widget child) => Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
    return Scaffold(
      backgroundColor: p.ground,
      appBar: AppBar(
        centerTitle: false,
        leading: IconButton(
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          icon: const Icon(Icons.arrow_back_rounded, size: 21),
          onPressed: onBack ?? () => Navigator.of(context).pop(),
        ),
        title: Text(title),
        actions: actions == null
            ? null
            : [...actions!, const SizedBox(width: 12)],
      ),
      bottomNavigationBar: MediaQuery.sizeOf(context).width < 1024
          ? navigation
          : null,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(child: column(child)),
            if (footer.isNotEmpty)
              Container(
                decoration: BoxDecoration(
                  color: p.surface,
                  border: Border(top: BorderSide(color: p.line)),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                child: Center(
                  heightFactor: 1,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: maxWidth - 32),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        for (final (i, button) in footer.indexed) ...[
                          if (i > 0) const SizedBox(width: 10),
                          button,
                        ],
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
