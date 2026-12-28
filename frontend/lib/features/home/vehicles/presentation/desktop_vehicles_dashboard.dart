import 'package:smart_emission_tracker/core/usecases/usecase.dart';
import 'package:smart_emission_tracker/core/widgets/app_header_bar.dart';
import 'package:smart_emission_tracker/core/widgets/mini_stat_card.dart';
import 'package:smart_emission_tracker/features/add_vehicle/presentation/widgets/add_vehicle_dialog.dart';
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

  /// Data gagal dimuat, jadi daftar kosong bukan berarti belum punya.
  final bool failed;
  final VoidCallback onRefresh;
  final VoidCallback onProfileTap;
  final VoidCallback onHistoryTap;
  const DesktopVehiclesDashboard({
    super.key,
    required this.vehicles,
    required this.totalEmissionGram,
    this.failed = false,
    required this.onRefresh,
    required this.onProfileTap,
    required this.onHistoryTap,
  });
  @override
  State<DesktopVehiclesDashboard> createState() =>
      _DesktopVehiclesDashboardState();
}

class _DesktopVehiclesDashboardState extends State<DesktopVehiclesDashboard> {
  int? _selectedId;
  List<VehicleRecapEntity> get _vehicles => widget.vehicles;
  VehicleRecapEntity? get _selected => _vehicles.firstWhere(
    (vehicle) => vehicle.id == _selectedId,
    orElse: () => _vehicles.isEmpty ? _emptyVehicle : _vehicles.first,
  );
  static const _emptyVehicle = VehicleRecapEntity(
    id: -1,
    vehicleName: '-',
    fuelType: '-',
    rataRataHarian: 0,
    co2Harian: 0,
    ch4Harian: 0,
    n2oHarian: 0,
  );

  Future<void> _confirmDelete(VehicleRecapEntity vehicle) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.vehiclesDeleteConfirmTitle),
        content: Text(
          l10n.vehiclesDeleteConfirmContent(
            vehicle.vehicleName,
            vehicle.plateNumber ?? '-',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.profileCancelButton),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(
              l10n.vehiclesDeleteButton,
              style: const TextStyle(color: colorDanger),
            ),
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
      color: AppPalette.of(context).ground,
      child: SingleChildScrollView(
        padding: AppPanel.pagePadding(context),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppHeaderBar(
              title: AppLocalizations.of(context)!.vehiclesTitle,
              subtitle: AppLocalizations.of(context)!.vehiclesSubtitle,
              onProfileTap: widget.onProfileTap,
              onHistoryTap: widget.onHistoryTap,
              onVehiclesTap: () {},
            ),
            const SizedBox(height: 22),
            if (!widget.failed) ...[
              _Metrics(
                vehicles: widget.vehicles,
                emission: widget.totalEmissionGram,
              ),
              const SizedBox(height: 18),
            ],
            LayoutBuilder(
              builder: (context, constraints) {
                final list = _VehicleList(
                  vehicles: vehicles,
                  failed: widget.failed,
                  selectedId: selected?.id,
                  onSelected: (vehicle) =>
                      setState(() => _selectedId = vehicle.id),
                  onRefresh: widget.onRefresh,
                  onDelete: _confirmDelete,
                );
                if (widget.failed) return list;
                final detail = _Detail(
                  vehicle: selected,
                  onRefresh: widget.onRefresh,
                );
                if (constraints.maxWidth < 1080) {
                  return Column(
                    children: [list, const SizedBox(height: 18), detail],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 3, child: list),
                    const SizedBox(width: 18),
                    Expanded(flex: 2, child: detail),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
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
    final withEfficiency = vehicles
        .where((e) => e.emissionPer100kmGram != null)
        .toList();
    final avgEfficiency = withEfficiency.isEmpty
        ? null
        : withEfficiency
                  .map((e) => e.emissionPer100kmGram!)
                  .reduce((a, b) => a + b) /
              withEfficiency.length;
    return MiniStatCardGrid(
      cards: [
        MiniStatCard(
          icon: AppDuotone.carProfile,
          label: l10n.adminTotalVehicles,
          value: '${vehicles.length}',
        ),
        MiniStatCard(icon: AppDuotone.steeringWheel, label: l10n.adminActiveVehicles, value: '$active'),
        MiniStatCard(
          icon: AppDuotone.gauge,
          label: l10n.vehiclesAvgEmission,
          value: avgEfficiency == null ? '-' : massParts(avgEfficiency).value,
          unit: avgEfficiency == null
              ? ''
              : '${massParts(avgEfficiency).unit}/100 km',
        ),
        MiniStatCard(
          icon: AppDuotone.cloud,
          label: l10n.overviewWeeklyEmissionTitle,
          value: (emission / 1000).toStringAsFixed(2),
          unit: 'kg',
        ),
      ],
    );
  }
}

class _VehicleList extends StatelessWidget {
  final List<VehicleRecapEntity> vehicles;
  final bool failed;
  final int? selectedId;
  final ValueChanged<VehicleRecapEntity> onSelected;
  final VoidCallback onRefresh;
  final ValueChanged<VehicleRecapEntity> onDelete;

  const _VehicleList({
    required this.vehicles,
    required this.failed,
    required this.selectedId,
    required this.onSelected,
    required this.onRefresh,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final l10n = AppLocalizations.of(context)!;
    return Container(
      decoration: AppPanel.decoration(p),
      clipBehavior: Clip.antiAlias,
      // Material agar sorotan baris terlihat di atas warna panel.
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
              child: AppPanelHeader(
                title: l10n.vehiclesListTitle,
                subtitle: l10n.vehiclesListSubtitle,
                trailing: FilledButton(
                  onPressed: () =>
                      AddVehicleDialog.show(context).then((_) => onRefresh()),
                  child: Text(l10n.profileAddVehicle),
                ),
              ),
            ),
            const Divider(),
            if (failed)
              AppLoadFailed(onRetry: onRefresh)
            else if (vehicles.isEmpty)
              AppMessage(text: l10n.vehiclesEmptyStateText)
            else
              for (final (i, vehicle) in vehicles.indexed) ...[
                if (i > 0) const Divider(),
                _VehicleRow(
                  vehicle: vehicle,
                  selected: vehicle.id == selectedId,
                  onTap: () => onSelected(vehicle),
                  onRefresh: onRefresh,
                  onDelete: () => onDelete(vehicle),
                ),
              ],
          ],
        ),
      ),
    );
  }
}

enum _RowAction { edit, history, delete }

class _VehicleRow extends StatelessWidget {
  final VehicleRecapEntity vehicle;
  final bool selected;
  final VoidCallback onTap, onRefresh, onDelete;

  const _VehicleRow({
    required this.vehicle,
    required this.selected,
    required this.onTap,
    required this.onRefresh,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final l10n = AppLocalizations.of(context)!;
    final soft = TextStyle(color: p.inkSoft, fontSize: 13, height: 1.45);
    final consumption = vehicle.fuelConsumptionKmPerLiter;
    final emission = vehicle.emissionPer100kmGram;
    final consumptionText = consumption == null
        ? '-'
        : '${consumption.toStringAsFixed(1)} km/liter';
    final emissionText = emission == null
        ? l10n.vehiclesNoEmissionData
        : '${formatMass(emission)} CO₂e / 100 km';

    return Semantics(
      selected: selected,
      child: InkWell(
        onTap: onTap,
        child: Ink(
          color: selected ? p.sunken : null,
          padding: const EdgeInsets.fromLTRB(20, 14, 10, 14),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth >= 560;
              return Row(
                children: [
                  _VehicleArt(vehicle: vehicle),
                  const SizedBox(width: 14),
                  Expanded(
                    flex: 3,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          vehicle.vehicleName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: p.ink,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          [
                            vehicle.plateNumber ?? '-',
                            vehicle.fuelType,
                            if (vehicle.year != null) '${vehicle.year}',
                          ].join(' · '),
                          style: soft,
                        ),
                        if (!wide) Text(emissionText, style: soft),
                        const SizedBox(height: 3),
                        _Status(active: vehicle.isActive),
                      ],
                    ),
                  ),
                  if (wide) ...[
                    const SizedBox(width: 14),
                    Expanded(
                      flex: 2,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            emissionText,
                            textAlign: TextAlign.right,
                            style: TextStyle(
                              color: emission == null ? p.inkFaint : p.ink,
                              fontSize: 13.5,
                              fontWeight: emission == null
                                  ? FontWeight.w400
                                  : FontWeight.w600,
                              fontFeatures: AppPalette.figures,
                            ),
                          ),
                          if (consumption != null)
                            Text(consumptionText, style: soft),
                        ],
                      ),
                    ),
                    const SizedBox(width: 4),
                  ],
                  PopupMenuButton<_RowAction>(
                    icon: Icon(
                      AppIcons.dotsThreeVertical,
                      color: p.inkSoft,
                      size: 20,
                    ),
                    onSelected: (action) => switch (action) {
                      _RowAction.edit => AddVehicleDialog.show(
                        context,
                        vehicleId: vehicle.id,
                      ).then((_) => onRefresh()),
                      _RowAction.history => VehicleHistoryDialog.show(
                        context,
                        vehicleId: vehicle.id,
                      ),
                      _RowAction.delete => onDelete(),
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: _RowAction.edit,
                        child: Text(l10n.vehiclesEditButton),
                      ),
                      PopupMenuItem(
                        value: _RowAction.history,
                        child: Text(l10n.navRiwayatShort),
                      ),
                      PopupMenuItem(
                        value: _RowAction.delete,
                        child: Text(
                          l10n.vehiclesDeleteButton,
                          style: TextStyle(color: p.danger),
                        ),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _Detail extends StatelessWidget {
  final VehicleRecapEntity? vehicle;
  final VoidCallback onRefresh;

  const _Detail({required this.vehicle, required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final l10n = AppLocalizations.of(context)!;
    final vehicle = this.vehicle;
    // Tanpa kendaraan, daftar di sebelahnya sudah mengatakannya; panel ini
    // tinggal menyisakan tips.
    if (vehicle == null) return const _MaintenanceTips();
    return Column(
      children: [
        AppPanel(
          icon: AppDuotone.carProfile,
          title: l10n.vehiclesDetailTitle,
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              OutlinedButton(
                onPressed: () =>
                    VehicleHistoryDialog.show(context, vehicleId: vehicle.id),
                child: Text(l10n.navRiwayatShort),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: () => AddVehicleDialog.show(
                  context,
                  vehicleId: vehicle.id,
                ).then((_) => onRefresh()),
                child: Text(l10n.vehiclesEditButton),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  _VehicleArt(vehicle: vehicle, large: true),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(vehicle.vehicleName, style: appPanelTitleStyle(p)),
                        const SizedBox(height: 2),
                        Text(
                          vehicle.plateNumber ?? '-',
                          style: TextStyle(color: p.inkSoft, fontSize: 14),
                        ),
                        const SizedBox(height: 4),
                        _Status(active: vehicle.isActive),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const Divider(),
              AppDetailList(
                items: {
                  l10n.vehiclesTypeLabel: _vehicleType(l10n, vehicle),
                  l10n.vehiclesFuelLabel: vehicle.fuelType,
                  l10n.vehiclesProductionYear: vehicle.year?.toString() ?? '-',
                  l10n.vehiclesFuelConsumptionAvg:
                      vehicle.fuelConsumptionKmPerLiter != null
                      ? '${vehicle.fuelConsumptionKmPerLiter!.toStringAsFixed(1)} km/liter'
                      : '-',
                  l10n.vehiclesEstimatedEmission:
                      vehicle.emissionPer100kmGram != null
                      ? '${formatMass(vehicle.emissionPer100kmGram!)} CO₂e / 100 km'
                      : l10n.vehiclesNoData,
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        _UsageStats(vehicleId: vehicle.id),
        const SizedBox(height: 18),
        const _MaintenanceTips(),
      ],
    );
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
  bool _failed = false;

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
      (_) => setState(() {
        _isLoading = false;
        _failed = true;
        _summary = VehicleEmissionSummaryEntity.empty;
      }),
      (summary) => setState(() {
        _failed = false;
        _isLoading = false;
        _summary = summary;
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final v = _summary.vehicles.isEmpty ? null : _summary.vehicles.first;
    return AppPanel(
      icon: AppDuotone.chartBar,
      title: l10n.vehiclesUsageStatsTitle,
      trailing: AppSelect<int>(
        options: {
          for (final days in _windowDays) days: _windowLabel(l10n, days),
        },
        selected: _days,
        onChanged: (value) {
          setState(() => _days = value);
          _fetch();
        },
      ),
      child: _isLoading && _summary.vehicles.isEmpty
          ? const Padding(
              padding: EdgeInsets.all(12),
              child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
            )
          : _failed
          ? AppLoadFailed(onRetry: _fetch)
          : AppFigures(
              minCellWidth: 120,
              items: [
                (
                  label: l10n.overviewTripsLabel,
                  value: l10n.vehiclesTripsWithUnit(v?.trips ?? 0),
                  color: null,
                ),
                (
                  label: l10n.overviewDistanceLabel,
                  value: '${(v?.distanceKm ?? 0).toStringAsFixed(1)} km',
                  color: null,
                ),
                (
                  label: l10n.overviewEmissionLabel,
                  value: v == null ? '-' : '${formatMass(v.emissionGram)} CO₂e',
                  color: null,
                ),
              ],
            ),
    );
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
        context: context,
        content: failure.message,
        bgColor: colorDanger,
      ),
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
                      title: Text(
                        tips[i].title,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(tips[i].description),
                    ),
                  ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.vehiclesCloseButton),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AppPanel(
      icon: AppDuotone.wrench,
      title: l10n.vehiclesMaintenanceTipsTitle,
      trailing: TextButton(
        onPressed: () => _showAll(context),
        child: Text(l10n.overviewViewAll),
      ),
      child: const EcoTipCarousel(),
    );
  }
}

class _VehicleArt extends StatelessWidget {
  final VehicleRecapEntity vehicle;
  final bool large;

  const _VehicleArt({required this.vehicle, this.large = false});

  @override
  Widget build(BuildContext context) => AppThumbnail(
    imageUrl: vehicle.photo,
    name: vehicle.vehicleName,
    size: large ? 76 : 60,
    radius: 16,
    icon: vehicleIconOf(vehicle.vehicleName),
  );
}

class _Status extends StatelessWidget {
  final bool active;

  const _Status({required this.active});

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final l10n = AppLocalizations.of(context)!;
    return AppStatus(
      label: active ? l10n.adminStatusActive : l10n.adminStatusInactive,
      color: active ? p.accent : p.inkFaint,
    );
  }
}

String _vehicleType(AppLocalizations l10n, VehicleRecapEntity v) =>
    isMotorcycle(v.vehicleName)
    ? l10n.vehiclesTypeMotorcycle
    : l10n.vehiclesTypeGeneric;
