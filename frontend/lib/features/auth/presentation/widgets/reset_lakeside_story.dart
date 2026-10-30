import 'package:smart_emission_tracker/imports.dart';

class ResetSceneBadge extends StatelessWidget {
  const ResetSceneBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
      decoration: BoxDecoration(
        color: dark ? const Color(0xE51A4C3D) : const Color(0xE5DFF4E9),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.eco_rounded,
            size: 19,
            color: dark ? const Color(0xFF65D894) : const Color(0xFF199A51),
          ),
          const SizedBox(width: 9),
          Flexible(
            child: Text(
              AppLocalizations.of(context)!.forgotPasswordSceneBadge,
              style: TextStyle(
                color: dark ? const Color(0xFF8BE2AA) : const Color(0xFF168339),
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ResetLakesideStory extends StatelessWidget {
  const ResetLakesideStory({super.key, this.compactHeight = false});
  final bool compactHeight;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final ink = dark ? const Color(0xFFF4F7FF) : const Color(0xFF102950);
    final secondary = dark ? const Color(0xFFE0E9F6) : const Color(0xFF354C6F);
    return LayoutBuilder(
      builder: (context, constraints) => FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: SizedBox(
          width: constraints.maxWidth.clamp(0.0, 530.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const ResetSceneBadge(),
              SizedBox(height: compactHeight ? 14 : 20),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: l10n.forgotPasswordDesktopHeroLine1),
                    TextSpan(
                      text: l10n.forgotPasswordHeroHighlight,
                      style: const TextStyle(color: Color(0xFF159A3C)),
                    ),
                  ],
                ),
                style: TextStyle(
                  color: ink,
                  fontSize: compactHeight ? 34 : 42,
                  height: 1.1,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -.8,
                ),
              ),
              SizedBox(height: compactHeight ? 12 : 16),
              SizedBox(
                width: 435,
                child: Text(
                  l10n.forgotPasswordDesktopSubtitle,
                  style: TextStyle(
                    color: secondary,
                    fontSize: compactHeight ? 15 : 17,
                    height: 1.45,
                  ),
                ),
              ),
              SizedBox(height: compactHeight ? 24 : 34),
              SizedBox(
                width: 470,
                child: Row(
                  children: [
                    Expanded(
                      child: _ResetFeature(
                        icon: Icons.eco_rounded,
                        color: const Color(0xFF16A34C),
                        tint: const Color(0xFFE1F5E9),
                        title: l10n.loginFeatureMeasureTitle,
                        subtitle: l10n.loginFeatureMeasureSubtitleDesktop,
                      ),
                    ),
                    Expanded(
                      child: _ResetFeature(
                        icon: Icons.location_on_rounded,
                        color: const Color(0xFF147FF8),
                        tint: const Color(0xFFDFEDFF),
                        title: l10n.authFeatureTrackTripsTitle,
                        subtitle: l10n.loginFeatureTrackSubtitle,
                      ),
                    ),
                    Expanded(
                      child: _ResetFeature(
                        icon: Icons.bar_chart_rounded,
                        color: const Color(0xFF9253D9),
                        tint: const Color(0xFFF0E8FF),
                        title: l10n.authFeatureViewStatsTitle,
                        subtitle: l10n.loginFeatureStatsSubtitleDesktop,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: compactHeight ? 22 : 36),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.format_quote_rounded,
                    color: Color(0xFF18A13F),
                    size: 36,
                  ),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Text(
                      l10n.forgotPasswordQuote,
                      style: TextStyle(
                        color: secondary,
                        fontSize: 14,
                        height: 1.45,
                        fontStyle: FontStyle.italic,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ResetFeature extends StatelessWidget {
  const _ResetFeature({
    required this.icon,
    required this.color,
    required this.tint,
    required this.title,
    required this.subtitle,
  });
  final IconData icon;
  final Color color;
  final Color tint;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: dark ? color.withValues(alpha: .18) : tint,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 33, color: color),
        ),
        const SizedBox(height: 10),
        Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: dark ? const Color(0xFFF4F7FF) : const Color(0xFF102950),
          ),
        ),
        const SizedBox(height: 5),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12.5,
            color: dark ? const Color(0xFFE0E9F6) : const Color(0xFF354C6F),
          ),
        ),
      ],
    );
  }
}
