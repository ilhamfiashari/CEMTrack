import 'package:smart_emission_tracker/core/usecases/usecase.dart';
import 'package:smart_emission_tracker/core/widgets/app_header_bar.dart';
import 'package:smart_emission_tracker/core/widgets/mini_stat_card.dart';
import 'package:smart_emission_tracker/features/add_vehicle/presentation/widgets/add_vehicle_dialog.dart';
import 'package:smart_emission_tracker/features/admin/home_admin/presentation/dashboard_colors.dart';
import 'package:smart_emission_tracker/features/eco_tips/domain/usecases/get_eco_tips_usecase.dart';
import 'package:smart_emission_tracker/features/eco_tips/presentation/widgets/eco_tip_carousel.dart';
import 'package:smart_emission_tracker/features/home/history/domain/entities/history_recap_entity.dart';
import 'package:smart_emission_tracker/features/home/history/presentation/bloc/history_bloc.dart';
import 'package:smart_emission_tracker/features/home/history/presentation/bloc/history_event.dart';
import 'package:smart_emission_tracker/features/home/statistics/domain/entities/vehicle_emission_summary_entity.dart';
import 'package:smart_emission_tracker/features/home/statistics/domain/usecases/get_vehicle_emission_summary_usecase.dart';
import 'package:smart_emission_tracker/features/vehicle_history/presentation/vehicle_history_dialog.dart';
import 'package:smart_emission_tracker/imports.dart';

/// Pengelolaan kendaraan desktop. Seluruh aksi meneruskan pengguna ke alur
/// tambah/edit/riwayat kendaraan yang sudah terdaftar pada router aplikasi.
/// "Statistik Penggunaan" mengambil data ASLI kendaraan yang sedang dipilih
/// lewat [GetVehicleEmissionSummaryUseCase] (endpoint yang sama dipakai
/// panel serupa di layar Statistik) - bukan total keseluruhan akun.
class DesktopVehiclesDashboard extends StatefulWidget {
  final List<VehicleRecapEntity> vehicles;
  final double totalEmissionGram;
  final VoidCallback onRefresh;
  final VoidCallback onProfileTap;
  final VoidCallback onHistoryTap;
  const DesktopVehiclesDashboard(
      {super.key,
      required this.vehicles,
      required this.totalEmissionGram,
      required this.onRefresh,
      required this.onProfileTap,
      required this.onHistoryTap});
  @override
  State<DesktopVehiclesDashboard> createState() =>
      _DesktopVehiclesDashboardState();
}

class _DesktopVehiclesDashboardState extends State<DesktopVehiclesDashboard> {
  int? _selectedId;
  List<VehicleRecapEntity> get _vehicles => widget.vehicles;
  VehicleRecapEntity? get _selected =>
      _vehicles.firstWhere((vehicle) => vehicle.id == _selectedId,
          orElse: () => _vehicles.isEmpty ? _emptyVehicle : _vehicles.first);
  static const _emptyVehicle = VehicleRecapEntity(
      id: -1,
      vehicleName: '-',
      fuelType: '-',
      rataRataHarian: 0,
      co2Harian: 0,
      ch4Harian: 0,
      n2oHarian: 0);

  Future<void> _confirmDelete(VehicleRecapEntity vehicle) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.vehiclesDeleteConfirmTitle),
        content: Text(l10n.vehiclesDeleteConfirmContent(
            vehicle.vehicleName, vehicle.plateNumber ?? '-')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.profileCancelButton),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.vehiclesDeleteButton,
                style: const TextStyle(color: colorDanger)),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() {
      if (_selectedId == vehicle.id) _selectedId = null;
    });
    context.read<HistoryBloc>().add(
          HistoryEvent.deleteVehicle(vehicleId: vehicle.id),
        );
  }

  @override
  Widget build(BuildContext context) {
    final vehicles = _vehicles;
    final selected = _selected?.id == -1 ? null : _selected;
    return ColoredBox(
        color: DashboardColors.background,
        child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(28, 22, 28, 28),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              AppHeaderBar(
                title: AppLocalizations.of(context)!.vehiclesTitle,
                subtitle: AppLocalizations.of(context)!.vehiclesSubtitle,
                vehicleCount: widget.vehicles.length,
                onProfileTap: widget.onProfileTap,
                onHistoryTap: widget.onHistoryTap,
                onVehiclesTap: () {},
              ),
              const SizedBox(height: 22),
              _Metrics(
                  vehicles: widget.vehicles,
                  emission: widget.totalEmissionGram),
              const SizedBox(height: 18),
              LayoutBuilder(builder: (context, constraints) {
                final list = _VehicleList(
                    vehicles: vehicles,
                    selectedId: selected?.id,
                    onSelected: (vehicle) =>
                        setState(() => _selectedId = vehicle.id),
                    onRefresh: widget.onRefresh,
                    onDelete: _confirmDelete);
                final detail =
                    _Detail(vehicle: selected, onRefresh: widget.onRefresh);
                if (constraints.maxWidth < 1080) {
                  return Column(children: [
                    list,
                    const SizedBox(height: 18),
                    detail,
                  ]);
                }
                return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 3, child: list),
                      const SizedBox(width: 18),
                      Expanded(flex: 2, child: detail),
                    ]);
              }),
            ])));
  }
}

class _Metrics extends StatelessWidget {
  final List<VehicleRecapEntity> vehicles;
  final double emission;
  const _Metrics({required this.vehicles, required this.emission});
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final active = vehicles.where((e) => e.isActive).length;
    final withEfficiency =
        vehicles.where((e) => e.emissionPer100kmGram != null).toList();
    final avgEfficiency = withEfficiency.isEmpty
        ? null
        : withEfficiency
                .map((e) => e.emissionPer100kmGram!)
                .reduce((a, b) => a + b) /
            withEfficiency.length;
    return MiniStatCardGrid(cards: [
      MiniStatCard(
          icon: Icons.directions_car_filled_rounded,
          iconColor: const Color(0xFF2563EB),
          label: l10n.adminTotalVehicles,
          value: '${vehicles.length}'),
      MiniStatCard(
          icon: Icons.eco_rounded,
          iconColor: colorSuccess,
          label: l10n.adminActiveVehicles,
          value: '$active'),
      MiniStatCard(
          icon: Icons.speed_rounded,
          iconColor: const Color(0xFF4F46E5),
          label: l10n.vehiclesAvgEmission,
          value: avgEfficiency == null ? '-' : avgEfficiency.toStringAsFixed(1),
          unit: avgEfficiency == null ? '' : 'g/100km'),
      MiniStatCard(
          icon: Icons.eco_rounded,
          iconColor: colorSuccess,
          label: l10n.vehiclesTotalEmissionThisMonth,
          value: (emission / 1000).toStringAsFixed(2),
          unit: 'kg'),
    ]);
  }
}

class _VehicleList extends StatelessWidget {
  final List<VehicleRecapEntity> vehicles;
  final int? selectedId;
  final ValueChanged<VehicleRecapEntity> onSelected;
  final VoidCallback onRefresh;
  final ValueChanged<VehicleRecapEntity> onDelete;
  const _VehicleList(
      {required this.vehicles,
      required this.selectedId,
      required this.onSelected,
      required this.onRefresh,
      required this.onDelete});
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.all(16),
      decoration: _card(),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        LayoutBuilder(builder: (context, constraints) {
          final l10n = AppLocalizations.of(context)!;
          final titleRow = Row(children: [
            const _SectionIcon(
                icon: Icons.directions_car_filled_rounded,
                color: Color(0xFF2563EB)),
            const SizedBox(width: 9),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(l10n.vehiclesListTitle, style: _sectionTitle()),
                  Text(l10n.vehiclesListSubtitle, style: _muted(13))
                ])),
          ]);
          final addButton = FilledButton.icon(
              onPressed: () =>
                  AddVehicleDialog.show(context).then((_) => onRefresh()),
              icon: const Icon(Icons.add_rounded, size: 19),
              label: Text(l10n.profileAddVehicle),
              style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 14)));

          // Tombol "Tambah Kendaraan" lebarnya tetap (tidak ikut mengecil
          // seperti judul/subjudul di Expanded) - di layar sempit, satu
          // Row untuk semuanya bisa kehabisan tempat dan overflow.
          // Ditumpuk vertikal saja di bawah breakpoint ini, tombolnya
          // melebar penuh.
          if (constraints.maxWidth < 480) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                titleRow,
                const SizedBox(height: 12),
                SizedBox(width: double.infinity, child: addButton),
              ],
            );
          }
          return Row(children: [Expanded(child: titleRow), addButton]);
        }),
        const SizedBox(height: 14),
        if (vehicles.isEmpty)
          const _Empty()
        else
          ...vehicles.map((vehicle) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _VehicleRow(
                  vehicle: vehicle,
                  selected: vehicle.id == selectedId,
                  onTap: () => onSelected(vehicle),
                  onRefresh: onRefresh,
                  onDelete: () => onDelete(vehicle))))
      ]));
}

class _VehicleRow extends StatelessWidget {
  final VehicleRecapEntity vehicle;
  final bool selected;
  final VoidCallback onTap, onRefresh, onDelete;
  const _VehicleRow(
      {required this.vehicle,
      required this.selected,
      required this.onTap,
      required this.onRefresh,
      required this.onDelete});
  Widget _menu(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return PopupMenuButton<String>(
      icon: Icon(Icons.more_vert_rounded, color: _mutedColor(), size: 19),
      onSelected: (value) {
        if (value == 'hapus') onDelete();
      },
      itemBuilder: (context) => [
        PopupMenuItem(
          value: 'hapus',
          child: Row(children: [
            const Icon(Icons.delete_outline, color: colorDanger, size: 18),
            const SizedBox(width: 8),
            Text(l10n.vehiclesDeleteButton),
          ]),
        ),
      ],
    );
  }

  Widget _infoColumn(BuildContext context, {required bool showNameRow}) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showNameRow) ...[
          Row(children: [
            Expanded(
                child: Text(vehicle.vehicleName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _sectionTitle())),
            const SizedBox(width: 8),
            _Status(active: vehicle.isActive),
            _menu(context),
          ]),
          const SizedBox(height: 4),
        ],
        _Plate(text: vehicle.plateNumber ?? '-'),
        const SizedBox(height: 10),
        Wrap(spacing: 16, runSpacing: 6, children: [
          _Inline(
              icon: Icons.directions_car_filled_rounded,
              text: _vehicleType(l10n, vehicle)),
          _Inline(
              icon: Icons.local_gas_station_rounded, text: vehicle.fuelType),
          _Inline(
              icon: Icons.calendar_today_outlined,
              text: l10n.vehiclesYearText(vehicle.year?.toString() ?? '-'))
        ]),
        const SizedBox(height: 10),
        Wrap(spacing: 18, runSpacing: 6, children: [
          _Inline(
              icon: Icons.local_gas_station_outlined,
              text: vehicle.fuelConsumptionKmPerLiter != null
                  ? '${vehicle.fuelConsumptionKmPerLiter!.toStringAsFixed(1)} km/liter'
                  : l10n.vehiclesFuelConsumptionUnknown,
              color: colorSuccess),
          _Inline(
              icon: Icons.cloud_outlined,
              text: vehicle.emissionPer100kmGram != null
                  ? '${_mass(vehicle.emissionPer100kmGram!)} / 100 km'
                  : l10n.vehiclesNoEmissionData)
        ]),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
              color: selected
                  ? kPrimaryColor.withAlpha(7)
                  : DashboardColors.cardBackground,
              border: Border.all(
                  color:
                      selected ? kPrimaryColor.withAlpha(140) : _borderColor()),
              borderRadius: BorderRadius.circular(12)),
          child: LayoutBuilder(builder: (context, constraints) {
            final actions = [
              IconButton(
                  onPressed: () =>
                      AddVehicleDialog.show(context, vehicleId: vehicle.id)
                          .then((_) => onRefresh()),
                  icon: const Icon(Icons.edit_outlined, color: kPrimaryColor)),
              OutlinedButton.icon(
                  onPressed: () =>
                      VehicleHistoryDialog.show(context, vehicleId: vehicle.id),
                  icon: const Icon(Icons.history_rounded, size: 17),
                  label: Text(AppLocalizations.of(context)!.navRiwayatShort))
            ];

            if (constraints.maxWidth < 520) {
              // Layar sempit (HP): elemen ditumpuk vertikal - baris
              // Row+Expanded+Column-lebar-tetap sebelumnya bisa overflow di
              // sini karena tidak ada cukup ruang untuk art + info + tombol
              // sekaligus berdampingan.
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Expanded(
                        child: Text(vehicle.vehicleName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: _sectionTitle())),
                    const SizedBox(width: 8),
                    _Status(active: vehicle.isActive),
                    _menu(context),
                  ]),
                  const SizedBox(height: 10),
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    _VehicleArt(vehicle: vehicle),
                    const SizedBox(width: 12),
                    Expanded(child: _infoColumn(context, showNameRow: false)),
                  ]),
                  const SizedBox(height: 12),
                  Row(children: [
                    Expanded(child: actions[0]),
                    const SizedBox(width: 8),
                    Expanded(child: actions[1]),
                  ]),
                ],
              );
            }

            return Row(children: [
              _VehicleArt(vehicle: vehicle),
              const SizedBox(width: 14),
              Expanded(child: _infoColumn(context, showNameRow: true)),
              const SizedBox(width: 10),
              Column(children: actions),
            ]);
          })));
}

class _Detail extends StatelessWidget {
  final VehicleRecapEntity? vehicle;
  final VoidCallback onRefresh;
  const _Detail({required this.vehicle, required this.onRefresh});
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (vehicle == null) {
      return Container(
          padding: const EdgeInsets.all(16),
          decoration: _card(),
          child: const _Empty());
    }
    return Column(children: [
      Container(
          padding: const EdgeInsets.all(16),
          decoration: _card(),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const _SectionIcon(
                  icon: Icons.directions_car_filled_rounded,
                  color: Color(0xFF2563EB)),
              const SizedBox(width: 9),
              Expanded(
                  child:
                      Text(l10n.vehiclesDetailTitle, style: _sectionTitle())),
              _Status(active: vehicle!.isActive)
            ]),
            const SizedBox(height: 18),
            Row(children: [
              _VehicleArt(vehicle: vehicle!, large: true),
              const SizedBox(width: 14),
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text(vehicle!.vehicleName, style: _sectionTitle()),
                    const SizedBox(height: 5),
                    _Plate(text: vehicle!.plateNumber ?? '-')
                  ])),
              OutlinedButton.icon(
                  onPressed: () =>
                      AddVehicleDialog.show(context, vehicleId: vehicle!.id)
                          .then((_) => onRefresh()),
                  icon: const Icon(Icons.edit_outlined, size: 16),
                  label: Text(l10n.vehiclesEditButton))
            ]),
            const SizedBox(height: 16),
            const Divider(),
            _DetailLine(
                icon: Icons.directions_car_filled_rounded,
                label: l10n.vehiclesTypeLabel,
                value: _vehicleType(l10n, vehicle!)),
            _DetailLine(
                icon: Icons.local_gas_station_rounded,
                label: l10n.vehiclesFuelLabel,
                value: vehicle!.fuelType),
            _DetailLine(
                icon: Icons.calendar_today_outlined,
                label: l10n.vehiclesProductionYear,
                value: vehicle!.year?.toString() ?? '-'),
            _DetailLine(
                icon: Icons.speed_rounded,
                label: l10n.vehiclesFuelConsumptionAvg,
                value: vehicle!.fuelConsumptionKmPerLiter != null
                    ? '${vehicle!.fuelConsumptionKmPerLiter!.toStringAsFixed(1)} km/liter'
                    : '-'),
            _DetailLine(
                icon: Icons.eco_rounded,
                label: l10n.vehiclesEstimatedEmission,
                value: vehicle!.emissionPer100kmGram != null
                    ? '${_mass(vehicle!.emissionPer100kmGram!)} / 100 km'
                    : l10n.vehiclesNoData),
          ])),
      const SizedBox(height: 18),
      _UsageStats(vehicleId: vehicle!.id),
      const SizedBox(height: 18),
      const _MaintenanceTips(),
    ]);
  }
}

/// "Statistik Penggunaan" - data ASLI kendaraan yang sedang dipilih untuk
/// rentang waktu yang dipilih (7/30/90 hari terakhir), lewat endpoint yang
/// sama dipakai panel serupa di layar Statistik. Sengaja TIDAK menampilkan
/// "Jadwal Servis" - tidak ada data jadwal servis di aplikasi ini.
class _UsageStats extends StatefulWidget {
  final int vehicleId;
  const _UsageStats({required this.vehicleId});

  @override
  State<_UsageStats> createState() => _UsageStatsState();
}

class _UsageStatsState extends State<_UsageStats> {
  static const _windowDays = [7, 30, 90];

  /// Label ditampilkan diterjemahkan lewat fungsi ini - nilai 'days' (7/30/
  /// 90) sendiri tetap dipakai apa adanya sebagai identifier/parameter
  /// request, tidak perlu diterjemahkan.
  String _windowLabel(AppLocalizations l10n, int days) => switch (days) {
        7 => l10n.vehiclesLast7Days,
        30 => l10n.vehiclesLast30Days,
        90 => l10n.vehiclesLast90Days,
        _ => '$days',
      };

  int _days = 30;
  VehicleEmissionSummaryEntity _summary = VehicleEmissionSummaryEntity.empty;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  @override
  void didUpdateWidget(covariant _UsageStats oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.vehicleId != widget.vehicleId) _fetch();
  }

  Future<void> _fetch() async {
    setState(() => _isLoading = true);
    final now = DateTime.now();
    final start = now.subtract(Duration(days: _days));
    final result = await sl<GetVehicleEmissionSummaryUseCase>().call(
      GetVehicleEmissionSummaryParams(
        vehicleId: widget.vehicleId.toString(),
        startDate: DateFormat('yyyy-MM-dd').format(start),
        endDate: DateFormat('yyyy-MM-dd').format(now),
      ),
    );
    if (!mounted) return;
    result.fold(
      (_) => setState(() => _isLoading = false),
      (summary) => setState(() {
        _isLoading = false;
        _summary = summary;
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final v = _summary.vehicles.isEmpty ? null : _summary.vehicles.first;
    return Container(
        padding: const EdgeInsets.all(16),
        decoration: _card(),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const _SectionIcon(
                icon: Icons.bar_chart_rounded, color: Color(0xFF4F46E5)),
            const SizedBox(width: 9),
            Expanded(
                child:
                    Text(l10n.vehiclesUsageStatsTitle, style: _sectionTitle())),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: DashboardColors.background,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: _borderColor()),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<int>(
                  value: _days,
                  isDense: true,
                  style: _body(13, FontWeight.w600),
                  items: _windowDays
                      .map((days) => DropdownMenuItem<int>(
                          value: days, child: Text(_windowLabel(l10n, days))))
                      .toList(),
                  onChanged: (value) {
                    if (value == null) return;
                    setState(() => _days = value);
                    _fetch();
                  },
                ),
              ),
            ),
          ]),
          const SizedBox(height: 14),
          if (_isLoading && _summary.vehicles.isEmpty)
            const Padding(
              padding: EdgeInsets.all(12),
              child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
            )
          else
            Row(children: [
              Expanded(
                  child: _Mini(
                      icon: Icons.alt_route_rounded,
                      label: l10n.overviewTripsLabel,
                      value: l10n.vehiclesTripsWithUnit(v?.trips ?? 0))),
              const SizedBox(width: 10),
              Expanded(
                  child: _Mini(
                      icon: Icons.route_rounded,
                      label: l10n.overviewDistanceLabel,
                      value: '${(v?.distanceKm ?? 0).toStringAsFixed(1)} km')),
              const SizedBox(width: 10),
              Expanded(
                  child: _Mini(
                      icon: Icons.eco_rounded,
                      label: l10n.vehiclesAvgEmission,
                      value: v == null ? '-' : _mass(v.emissionGram))),
            ]),
        ]));
  }
}

/// "Tips Perawatan & Emisi" - memakai sumber tips yang sama (admin-managed)
/// dengan kartu "Tips Ramah Lingkungan" di Beranda; "Lihat Semua" membuka
/// daftar lengkapnya di dialog, bukan tautan kosong.
class _MaintenanceTips extends StatelessWidget {
  const _MaintenanceTips();

  Future<void> _showAll(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final result = await sl<GetEcoTipsUseCase>().call(NoParams());
    if (!context.mounted) return;
    result.fold(
      (failure) => CommonUtils.showSnackbar(
          context: context, content: failure.message, bgColor: colorDanger),
      (tips) => showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(l10n.vehiclesMaintenanceTipsTitle),
          content: SizedBox(
            width: 380,
            child: tips.isEmpty
                ? Text(l10n.vehiclesNoTips)
                : ListView.separated(
                    shrinkWrap: true,
                    itemCount: tips.length,
                    separatorBuilder: (_, __) => const Divider(),
                    itemBuilder: (context, i) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.lightbulb_outline_rounded,
                          color: colorSuccess),
                      title: Text(tips[i].title,
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text(tips[i].description),
                    ),
                  ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(l10n.vehiclesCloseButton)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _card(),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const _SectionIcon(icon: Icons.eco_rounded, color: colorSuccess),
          const SizedBox(width: 9),
          Expanded(
              child: Text(l10n.vehiclesMaintenanceTipsTitle,
                  style: _sectionTitle())),
          TextButton(
              onPressed: () => _showAll(context),
              child: Text(l10n.overviewViewAll)),
        ]),
        const SizedBox(height: 10),
        const EcoTipCarousel(),
      ]),
    );
  }
}

class _Mini extends StatelessWidget {
  final IconData icon;
  final String label, value;
  const _Mini({required this.icon, required this.label, required this.value});
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
          color: kPrimaryColor.withAlpha(5),
          borderRadius: BorderRadius.circular(10)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, color: kPrimaryColor, size: 18),
        const SizedBox(height: 6),
        Text(label, style: _muted(12)),
        Text(value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: _body(13, FontWeight.w800))
      ]));
}

class _VehicleArt extends StatelessWidget {
  final VehicleRecapEntity vehicle;
  final bool large;
  const _VehicleArt({required this.vehicle, this.large = false});
  @override
  Widget build(BuildContext context) => Container(
      width: large ? 96 : 118,
      height: large ? 72 : 92,
      decoration: BoxDecoration(
          color: kPrimaryColor.withAlpha(8),
          borderRadius: BorderRadius.circular(12)),
      clipBehavior: Clip.antiAlias,
      child: vehicle.photo?.isNotEmpty == true
          ? WidgetNetworkImage(
              imageUrl: vehicle.photo,
              width: large ? 96 : 118,
              height: large ? 72 : 92)
          : Icon(_vehicleIcon(vehicle),
              color: kPrimaryColor, size: large ? 40 : 48));
}

class _SectionIcon extends StatelessWidget {
  final IconData icon;
  final Color color;
  const _SectionIcon({required this.icon, required this.color});
  @override
  Widget build(BuildContext context) => Container(
      width: 34,
      height: 34,
      decoration:
          BoxDecoration(color: color.withAlpha(18), shape: BoxShape.circle),
      child: Icon(icon, color: color, size: 18));
}

class _Status extends StatelessWidget {
  final bool active;
  const _Status({required this.active});
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
          color: (active ? colorSuccess : colorDanger).withAlpha(12),
          borderRadius: BorderRadius.circular(10)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.circle, color: active ? colorSuccess : colorDanger, size: 7),
        const SizedBox(width: 4),
        Text(
            active
                ? AppLocalizations.of(context)!.adminStatusActive
                : AppLocalizations.of(context)!.adminStatusInactive,
            style: TextStyle(
                color: active ? colorSuccess : colorDanger,
                fontSize: 12,
                fontWeight: FontWeight.w700))
      ]));
}

class _Plate extends StatelessWidget {
  final String text;
  const _Plate({required this.text});
  @override
  Widget build(BuildContext context) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
          color: kPrimaryColor.withAlpha(8),
          borderRadius: BorderRadius.circular(6)),
      child: Text(text, style: _body(12, FontWeight.w700)));
}

class _Inline extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color? color;
  const _Inline({required this.icon, required this.text, this.color});
  @override
  Widget build(BuildContext context) =>
      Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, color: color ?? _mutedColor(), size: 15),
        const SizedBox(width: 5),
        Text(text,
            style: TextStyle(
                color: color ?? _mutedColor(),
                fontSize: 12,
                fontWeight: FontWeight.w600))
      ]);
}

class _DetailLine extends StatelessWidget {
  final IconData icon;
  final String label, value;
  const _DetailLine(
      {required this.icon, required this.label, required this.value});
  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(children: [
        Icon(icon, color: _mutedColor(), size: 17),
        const SizedBox(width: 9),
        Expanded(child: Text(label, style: _muted(14))),
        Text(value, style: _body(13, FontWeight.w700))
      ]));
}

class _Empty extends StatelessWidget {
  const _Empty();
  @override
  Widget build(BuildContext context) => Padding(
      padding: const EdgeInsets.all(28),
      child: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.directions_car_outlined, color: _mutedColor(), size: 32),
        const SizedBox(height: 8),
        Text(AppLocalizations.of(context)!.vehiclesEmptyStateText,
            style: _muted(15))
      ])));
}

IconData _vehicleIcon(VehicleRecapEntity v) =>
    v.vehicleName.toLowerCase().contains('motor')
        ? Icons.two_wheeler_rounded
        : Icons.directions_car_filled_rounded;
String _vehicleType(AppLocalizations l10n, VehicleRecapEntity v) =>
    v.vehicleName.toLowerCase().contains('motor')
        ? l10n.vehiclesTypeMotorcycle
        : l10n.vehiclesTypeGeneric;
String _mass(double grams) => grams >= 1000
    ? '${(grams / 1000).toStringAsFixed(2)} kg CO₂e'
    : '${grams.toStringAsFixed(1)} g CO₂e';
BoxDecoration _card({double radius = 14}) => BoxDecoration(
    color: DashboardColors.cardBackground,
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: DashboardColors.border),
    boxShadow: ThemeCubit.isDarkActive
        ? null
        : const [
            BoxShadow(
                color: Color(0x0A0F172A), blurRadius: 18, offset: Offset(0, 5))
          ]);
Color _textColor() => DashboardColors.textPrimary;
Color _mutedColor() => DashboardColors.textSecondary;
Color _borderColor() => DashboardColors.border;
TextStyle _sectionTitle() =>
    TextStyle(color: _textColor(), fontSize: 16, fontWeight: FontWeight.w800);
TextStyle _muted(double s) => TextStyle(color: _mutedColor(), fontSize: s);
TextStyle _body(double s, FontWeight w) =>
    TextStyle(color: _textColor(), fontSize: s, fontWeight: w);
