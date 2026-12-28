import '../../../../../../core/widgets/charts/small_charts.dart';
import '../../../../../../imports.dart';
import '../../../domain/models/admin_dashboard_response_model.dart';

/// Gas yang dipakai untuk mengurutkan peringkat.
enum _RankBy { total, co2, ch4, n2o }

typedef _Ranked = ({String name, String? photo, Map<_RankBy, num> kg});

/// Lima kendaraan dengan emisi tertinggi.
class TopVehiclesSection extends StatelessWidget {
  final AdminDashboardResponse data;

  const TopVehiclesSection({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return _RankingPanel(
      title: l10n.adminTopVehiclesTitle,
      emptyText: l10n.adminTopVehiclesEmpty,
      vehicles: true,
      items: [
        for (final v in data.topVehicles)
          (
            name: v.name,
            photo: v.photo,
            kg: {
              _RankBy.total: v.totalEmissionKg,
              _RankBy.co2: v.co2Kg,
              _RankBy.ch4: v.ch4Kg,
              _RankBy.n2o: v.n2oKg,
            },
          ),
      ],
    );
  }
}

/// Lima pengguna dengan emisi tertinggi.
class TopUsersSection extends StatelessWidget {
  final AdminDashboardResponse data;

  const TopUsersSection({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return _RankingPanel(
      title: l10n.adminTopUsersTitle,
      emptyText: l10n.adminNoUserData,
      items: [
        for (final u in data.topUsers)
          (
            name: u.name,
            photo: u.photo,
            kg: {
              _RankBy.total: u.totalEmissionKg,
              _RankBy.co2: u.co2Kg,
              _RankBy.ch4: u.ch4Kg,
              _RankBy.n2o: u.n2oKg,
            },
          ),
      ],
    );
  }
}

class _RankingPanel extends StatefulWidget {
  final String title;
  final String emptyText;
  final bool vehicles;
  final List<_Ranked> items;

  const _RankingPanel({
    required this.title,
    required this.emptyText,
    this.vehicles = false,
    required this.items,
  });

  @override
  State<_RankingPanel> createState() => _RankingPanelState();
}

class _RankingPanelState extends State<_RankingPanel> {
  _RankBy _by = _RankBy.total;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    double kg(_Ranked item) => (item.kg[_by] ?? 0).toDouble();
    // Backend mengirim semua barisnya: lima teratas berbeda untuk tiap gas.
    final top = ([
      ...widget.items,
    ]..sort((a, b) => kg(b).compareTo(kg(a)))).take(5).toList();
    final highest = top.isEmpty ? 0.0 : kg(top.first);

    return AppPanel(
      icon: AppDuotone.trophy,
      title: widget.title,
      trailing: AppSelect<_RankBy>(
        selected: _by,
        onChanged: (value) => setState(() => _by = value),
        options: {
          _RankBy.total: l10n.adminSortTotalEmission,
          _RankBy.co2: 'CO₂',
          _RankBy.ch4: 'CH₄',
          _RankBy.n2o: 'N₂O',
        },
      ),
      child: top.isEmpty
          ? AppMessage(text: widget.emptyText)
          : Column(
              children: [
                for (final (index, item) in top.indexed) ...[
                  if (index > 0) const Divider(height: 1),
                  _RankingRow(
                    rank: index + 1,
                    name: item.name,
                    photo: item.photo,
                    icon: widget.vehicles ? vehicleIconOf(item.name) : null,
                    kg: kg(item),
                    share: highest > 0 ? kg(item) / highest : 0,
                  ),
                ],
              ],
            ),
    );
  }
}

class _RankingRow extends StatelessWidget {
  final int rank;
  final String name;
  final String? photo;
  final IconData? icon;
  final double kg;

  /// Dibanding peringkat pertama, supaya selisihnya terbaca.
  final double share;

  const _RankingRow({
    required this.rank,
    required this.name,
    required this.photo,
    required this.icon,
    required this.kg,
    required this.share,
  });

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final first = rank == 1;
    final name = Text(
      this.name,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        color: p.ink,
        fontSize: first ? 16 : 14,
        fontWeight: first ? FontWeight.w700 : FontWeight.w600,
      ),
    );
    return Padding(
      padding: EdgeInsets.only(top: first ? 2 : 11, bottom: first ? 16 : 11),
      child: Row(
        children: [
          SizedBox(
            width: 26,
            child: Text(
              '$rank',
              style: TextStyle(
                color: first ? p.ink : p.inkFaint,
                fontSize: first ? 20 : 14,
                fontWeight: first ? FontWeight.w800 : FontWeight.w600,
                fontFeatures: AppPalette.figures,
              ),
            ),
          ),
          AppThumbnail(
            imageUrl: photo,
            name: this.name,
            size: first ? 52 : 34,
            icon: icon,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Expanded(child: name),
                    const SizedBox(width: 12),
                    Text(
                      '${kg.toStringAsFixed(2)} kg',
                      style: TextStyle(
                        color: p.ink,
                        fontSize: first ? 18 : 14,
                        fontWeight: first ? FontWeight.w800 : FontWeight.w600,
                        fontFeatures: AppPalette.figures,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 7),
                ShareBar(share: share, color: p.co2, height: first ? 10 : 6),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
