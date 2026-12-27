import 'dart:convert';

import 'package:smart_emission_tracker/core/widgets/charts/small_charts.dart';
import 'package:smart_emission_tracker/core/widgets/scene_hero.dart';
import 'package:smart_emission_tracker/features/auth/data/models/user_model.dart';
import 'package:smart_emission_tracker/features/home/profile/presentation/profile_refresh_controller.dart';
import 'package:smart_emission_tracker/imports.dart';

/// Upper limit of a week, in grams CO₂e.
const overviewWeeklyLimitGram = 25000.0;

/// The opening of the home page: this week's emission on the living scene.
class OverviewHero extends StatefulWidget {
  const OverviewHero({
    super.key,
    required this.emissionGram,
    required this.changePct,
    required this.hasTrips,
    required this.failed,
    required this.onStart,
  });

  final double emissionGram;

  /// Against last week; null when it is not known.
  final double? changePct;
  final bool hasTrips;

  /// The figures could not be loaded: the hero then shows none.
  final bool failed;
  final VoidCallback onStart;

  @override
  State<OverviewHero> createState() => _OverviewHeroState();
}

class _OverviewHeroState extends State<OverviewHero> {
  String? _name;

  @override
  void initState() {
    super.initState();
    _loadName();
    if (sl.isRegistered<ProfileRefreshController>()) {
      sl<ProfileRefreshController>().addListener(_loadName);
    }
  }

  @override
  void dispose() {
    if (sl.isRegistered<ProfileRefreshController>()) {
      sl<ProfileRefreshController>().removeListener(_loadName);
    }
    super.dispose();
  }

  Future<void> _loadName() async {
    try {
      final saved = await CommonUtils.readFromSecureStorage(
        key: CommonConstants.userData,
      );
      if (saved.isEmpty) return;
      final user = UserModel.fromJson(jsonDecode(saved)).toEntity();
      final first = user.name.trim().split(RegExp(r'\s+')).first;
      if (mounted && first.isNotEmpty) setState(() => _name = first);
    } catch (_) {
      // The greeting reads well without a name.
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final greeting = greetingFor(l10n, DateTime.now());
    final name = _name;
    final mass = massParts(widget.emissionGram);
    final change = widget.changePct;
    final (note, icon) = !widget.hasTrips
        ? (l10n.overviewHeroEmpty, null)
        : switch (change) {
            null => (null, null),
            0 => (l10n.overviewEmissionSame, null),
            < 0 => (
              l10n.overviewEmissionLower((-change).toStringAsFixed(1)),
              Icons.south_east_rounded,
            ),
            _ => (
              l10n.overviewEmissionHigher(change.toStringAsFixed(1)),
              Icons.north_east_rounded,
            ),
          };
    return SceneHero(
      aside: widget.failed
          ? null
          : OverviewTargetCard(emissionGram: widget.emissionGram),
      child: SceneHeroText(
        greeting: name == null ? greeting : l10n.greetingName(greeting, name),
        label: l10n.overviewWeeklyEmissionTitle,
        value: widget.failed ? '-' : mass.value,
        unit: widget.failed ? '' : '${mass.unit} CO₂e',
        note: widget.failed ? null : note,
        noteIcon: icon,
        action: FilledButton(
          onPressed: widget.onStart,
          style: FilledButton.styleFrom(
            minimumSize: const Size(0, 48),
            padding: const EdgeInsets.symmetric(horizontal: 26),
            textStyle: const TextStyle(
              fontFamily: kAppFontFamily,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          child: Text(l10n.overviewStartMeasurement),
        ),
      ),
    );
  }
}

/// How much of the weekly limit is used.
class OverviewTargetCard extends StatelessWidget {
  const OverviewTargetCard({
    super.key,
    required this.emissionGram,
    this.row = false,
  });

  final double emissionGram;

  /// Gauge beside the text, for a card as wide as the page.
  final bool row;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final l10n = AppLocalizations.of(context)!;
    final share = emissionGram / overviewWeeklyLimitGram;
    final color = share > 1
        ? p.danger
        : share > .75
        ? p.ch4
        : p.co2;
    final message = share > 1
        ? l10n.overviewTargetOverMessage
        : share > .75
        ? l10n.overviewTargetAlmostMessage
        : l10n.overviewTargetGoodMessage;
    final gauge = ArcGauge(
      value: share,
      color: color,
      size: row ? 108 : 138,
      stroke: row ? 10 : 12,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          '${(share * 100).toStringAsFixed(0)}%',
          style: TextStyle(
            color: p.ink,
            fontSize: row ? 24 : 30,
            fontWeight: FontWeight.w800,
            letterSpacing: -.8,
            fontFeatures: AppPalette.figures,
          ),
        ),
      ),
    );
    final align = row ? TextAlign.start : TextAlign.center;
    final text = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: row
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      children: [
        Text(
          l10n.overviewTargetOf((emissionGram / 1000).toStringAsFixed(1)),
          textAlign: align,
          style: TextStyle(
            color: p.ink,
            fontSize: 15,
            fontWeight: FontWeight.w700,
            fontFeatures: AppPalette.figures,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          message,
          textAlign: align,
          style: TextStyle(color: p.inkSoft, fontSize: 13, height: 1.45),
        ),
      ],
    );
    final title = Text(
      l10n.overviewEmissionTargetTitle,
      textAlign: align,
      style: appPanelTitleStyle(p).copyWith(fontSize: 15),
    );
    return AppPanel(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
      child: row
          ? Row(
              children: [
                gauge,
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [title, const SizedBox(height: 6), text],
                  ),
                ),
              ],
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [title, const SizedBox(height: 14), gauge, text],
            ),
    );
  }
}
