import 'package:smart_emission_tracker/core/usecases/usecase.dart';
import 'package:smart_emission_tracker/features/add_vehicle/domain/entities/vehicle_entity.dart';
import 'package:smart_emission_tracker/features/add_vehicle/presentation/bloc/add_vehicle_bloc.dart';
import 'package:smart_emission_tracker/features/add_vehicle/presentation/widgets/vehicle_picker_bottom_sheet.dart';
import 'package:smart_emission_tracker/features/emission_insight/domain/usecases/get_emission_insight_usecase.dart';
import 'package:smart_emission_tracker/features/home/dashboard/presentation/bloc/dashboard_bloc.dart';
import 'package:smart_emission_tracker/features/home/dashboard/presentation/bloc/dashboard_event.dart';
import 'package:smart_emission_tracker/features/home/dashboard/presentation/bloc/dashboard_state.dart';
import 'package:smart_emission_tracker/imports.dart';
import 'package:smart_emission_tracker/shared/presentation/widgets/elevated_button_widget.dart';

class TrackingWidget extends StatefulWidget {
  final String status;
  final bool isReadyToTrack;
  final Function(String) onStatusChanged;
  final VoidCallback? onHistoryTap;

  const TrackingWidget({
    super.key,
    required this.status,
    this.isReadyToTrack = false,
    required this.onStatusChanged,
    this.onHistoryTap,
  });

  @override
  State<TrackingWidget> createState() => _TrackingWidgetState();
}

class _TrackingWidgetState extends State<TrackingWidget> {
  // Fallback kalau insight dari backend gagal/belum sempat dimuat, supaya
  // kartu "Tahukah Anda?" tidak pernah tampil kosong.
  String _insightTitle = 'Tahukah Anda?';
  String _insightDescription =
      'Mengemudi dengan kecepatan stabil antara 40-60 km/jam dapat '
      'menurunkan emisi CO2 hingga 20%.';

  @override
  void initState() {
    super.initState();
    _loadInsight();
  }

  Future<void> _loadInsight() async {
    final result = await sl<GetEmissionInsightUseCase>().call(NoParams());
    if (!mounted) return;

    result.fold(
      (_) => null,
      (insight) => setState(() {
        _insightTitle = insight.title;
        _insightDescription = insight.description;
      }),
    );
  }

  Future<void> _openVehicleBottomSheet() async {
    final bloc = sl<AddVehicleBloc>();
    final selectedVehicle = await showModalBottomSheet<VehicleEntity>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return BlocProvider.value(
          value: bloc,
          child: VehiclePickerBottomSheet(
            onVehicleSelected: (vehicle) {
              context.read<DashboardBloc>().add(
                    DashboardEvent.setSelectedVehicle(vehicle: vehicle),
                  );

              Navigator.of(sheetContext).pop(vehicle);
            },
          ),
        );
      },
    );

    if (!mounted || selectedVehicle == null) return;

    if (mounted) {
      widget.onStatusChanged('tracking');
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DashboardBloc, DashboardState>(
      builder: (context, state) {
        final trackingData = state.trackingEntity;

        return Container(
          color: ThemeCubit.isDarkActive ? colorBlackSolid : Colors.white,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildStatsCard(trackingData),
              const SizedBox(height: 24),
              _buildBorderedRow([
                _buildLocationTimeItem(
                  icon: Icons.adjust,
                  iconColor: colorSuccess,
                  label: 'Lokasi Awal',
                  labelColor: colorSuccess,
                  value: trackingData.startLocationName ?? '-',
                  subtitle: trackingData.startLocationName != null
                      ? 'Tercatat'
                      : (widget.status == 'tracking'
                          ? 'Mencari lokasi...'
                          : 'Belum dimulai'),
                ),
                _buildLocationTimeItem(
                  icon: Icons.location_on,
                  iconColor: colorDanger,
                  label: 'Lokasi Akhir',
                  labelColor: colorDanger,
                  value: trackingData.endLocationName ?? '-',
                  subtitle: trackingData.endLocationName != null
                      ? 'Tercatat'
                      : 'Belum selesai',
                ),
              ]),
              const SizedBox(height: 24),
              _buildBorderedRow([
                _buildLocationTimeItem(
                  icon: Icons.play_circle_outline_rounded,
                  iconColor: colorSuccess,
                  label: 'Waktu Mulai',
                  labelColor: colorSuccess,
                  value: trackingData.startTime != null
                      ? DateFormat('HH:mm').format(trackingData.startTime!)
                      : '--:--',
                  subtitle: trackingData.startTime != null
                      ? DateFormat('d MMM yyyy').format(trackingData.startTime!)
                      : '-',
                ),
                _buildLocationTimeItem(
                  icon: Icons.stop_circle_outlined,
                  iconColor: colorDanger,
                  label: 'Waktu Selesai',
                  labelColor: colorDanger,
                  value: trackingData.endTime != null
                      ? DateFormat('HH:mm').format(trackingData.endTime!)
                      : '--:--',
                  subtitle: trackingData.endTime != null
                      ? DateFormat('d MMM yyyy').format(trackingData.endTime!)
                      : '-',
                ),
              ]),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Emisi Hari Ini',
                    style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                        color: ThemeCubit.isDarkActive
                            ? Colors.white
                            : const Color(0xFF1E232C)),
                  ),
                  GestureDetector(
                    onTap: widget.onHistoryTap,
                    child: Row(
                      children: [
                        Text('Lihat Detail',
                            style: styleTextPrimary(weight: FontWeight.w600)),
                        const Icon(Icons.chevron_right,
                            size: 18, color: kPrimaryColor),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildEmissionCard(
                      icon: 'assets/icons/ic_leaf.png',
                      color: colorSuccess,
                      gasLabel: _gasLabel('CO', '2'),
                      value: trackingData.co2?.toStringAsFixed(2) ?? '0',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildEmissionCard(
                      icon: 'assets/icons/ic_ch4.png',
                      color: kSecondaryColor,
                      gasLabel: _gasLabel('CH', '4'),
                      value: trackingData.nmvoc?.toStringAsFixed(2) ?? '0',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildEmissionCard(
                      icon: 'assets/icons/ic_n2o.png',
                      color: colorWarning,
                      gasLabel: _gasLabel('N', '2', suffix: 'O'),
                      value: trackingData.n2o?.toStringAsFixed(2) ?? '0',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              _buildStatusBanner(),
              const SizedBox(height: 16),
              _buildTipCard(),
              const SizedBox(height: 24),
              ElevatedButtonWidget(
                borderRadius: 30,
                label: widget.status == 'idle'
                    ? 'Mulai Pengukuran'
                    : widget.status == 'tracking'
                        ? 'Hentikan Pengukuran'
                        : 'Menyimpan data',
                bgColor: widget.status == 'idle'
                    ? (widget.isReadyToTrack ? kPrimaryColor : Colors.grey)
                    : widget.status == 'tracking'
                        ? colorDanger
                        : Colors.grey,
                leading: Icon(
                  widget.status == 'idle'
                      ? Icons.play_arrow
                      : widget.status == 'tracking'
                          ? Icons.fiber_manual_record
                          : Icons.stop,
                  color: colorWhite,
                ),
                onTap: () async {
                  if (widget.status == 'idle') {
                    if (!widget.isReadyToTrack) {
                      CommonUtils.showSnackbar(
                        context: context,
                        content: 'Mohon tunggu lokasi GPS dan peta siap.',
                        bgColor: Colors.orange,
                      );
                      return;
                    }

                    await _openVehicleBottomSheet();
                  } else if (widget.status == 'tracking') {
                    widget.onStatusChanged('stopping');
                  } else {
                    widget.onStatusChanged('idle');
                  }
                },
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBorderedRow(List<Widget> children) {
    final isDark = ThemeCubit.isDarkActive;
    final borderColor = isDark ? Colors.white24 : Colors.grey.shade300;

    final withDividers = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      if (i > 0) {
        withDividers.add(Container(width: 1, color: borderColor));
      }
      withDividers.add(Expanded(child: children[i]));
    }

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        border: Border.all(color: borderColor),
        borderRadius: BorderRadius.circular(16),
      ),
      // IntrinsicHeight + stretch supaya divider vertikal selalu mengikuti
      // tinggi konten yang sebenarnya - kalau tidak, divider dengan tinggi
      // tetap (mis. 48) akan terlihat terlalu pendek/tumpang tindih begitu
      // salah satu sisi (mis. nama lokasi hasil reverse geocoding) wrap
      // jadi 2 baris sementara sisi lainnya cuma 1 baris.
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: withDividers,
        ),
      ),
    );
  }

  Widget _buildLocationTimeItem({
    required IconData icon,
    required Color iconColor,
    required String label,
    required Color labelColor,
    required String value,
    required String subtitle,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            margin: const EdgeInsets.only(top: 2),
            decoration: BoxDecoration(
                color: iconColor.withAlpha(25), shape: BoxShape.circle),
            child: Icon(icon, size: 20, color: iconColor),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: labelColor)),
                const SizedBox(height: 2),
                Text(
                  value,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                      color: ThemeCubit.isDarkActive
                          ? Colors.white
                          : const Color(0xFF1E232C)),
                ),
                Text(subtitle, style: styleTextGrey(fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsCard(dynamic trackingData) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        border: Border.all(
            color: ThemeCubit.isDarkActive
                ? Colors.white24
                : Colors.grey.shade300),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _buildStatChip(
                  icon: Icons.route_outlined,
                  color: kSecondaryColor,
                  value: trackingData.distance?.toStringAsFixed(0) ?? '0',
                  label: 'Jarak',
                  unit: 'km',
                ),
              ),
              Expanded(
                child: _buildStatChip(
                  icon: Icons.timer_outlined,
                  color: colorSuccess,
                  value: trackingData.duration ?? '00:00:00',
                  label: 'Durasi',
                  unit: 'jam',
                ),
              ),
              Expanded(
                child: _buildStatChip(
                  icon: Icons.speed_rounded,
                  color: colorInfo,
                  value: (trackingData.speed ?? 0).toStringAsFixed(1),
                  label: 'Kecepatan Rata-rata',
                  unit: 'km/jam',
                ),
              ),
            ],
          ),
          if (widget.status == 'tracking') ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color:
                    _trafficColor(trackingData.trafficCondition).withAlpha(30),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                trackingData.trafficCondition ?? 'Tidak Macet',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: _trafficColor(trackingData.trafficCondition),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatChip({
    required IconData icon,
    required Color color,
    required String value,
    required String label,
    required String unit,
  }) {
    return Column(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration:
              BoxDecoration(color: color.withAlpha(25), shape: BoxShape.circle),
          child: Icon(icon, size: 20, color: color),
        ),
        const SizedBox(height: 6),
        Text(value,
            style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: ThemeCubit.isDarkActive
                    ? Colors.white
                    : const Color(0xFF1E232C))),
        Text(label,
            style: styleTextGrey(fontSize: 12), textAlign: TextAlign.center),
        Text(unit, style: styleTextGrey(fontSize: 10)),
      ],
    );
  }

  Widget _gasLabel(String main, String sub, {String? suffix}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(main, style: styleTextGrey(fontSize: 12)),
        Text(sub, style: styleTextGrey(fontSize: 8)),
        if (suffix != null) Text(suffix, style: styleTextGrey(fontSize: 12)),
      ],
    );
  }

  Widget _buildEmissionCard({
    required String icon,
    required Color color,
    required Widget gasLabel,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      decoration: BoxDecoration(
        border: Border.all(
            color: ThemeCubit.isDarkActive
                ? Colors.white24
                : Colors.grey.shade300),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
                color: color.withAlpha(25), shape: BoxShape.circle),
            padding: const EdgeInsets.all(8),
            child: Image.asset(icon),
          ),
          const SizedBox(height: 8),
          Text(value,
              style: TextStyle(
                  fontWeight: FontWeight.bold, fontSize: 18, color: color)),
          gasLabel,
          Text('g/hari', style: styleTextGrey(fontSize: 11)),
        ],
      ),
    );
  }

  Widget _buildStatusBanner() {
    final gpsReady = widget.isReadyToTrack;
    final isDark = ThemeCubit.isDarkActive;
    final idleGrey = isDark ? Colors.grey.shade400 : Colors.grey.shade700;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
      decoration: BoxDecoration(
        color: (gpsReady ? colorSuccess : Colors.grey).withAlpha(20),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Row(
              children: [
                Icon(
                  gpsReady ? Icons.check_circle : Icons.hourglass_bottom,
                  size: 18,
                  color: gpsReady ? colorSuccess : Colors.grey,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        gpsReady ? 'GPS Aktif' : 'Mencari GPS',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                          color: gpsReady ? colorSuccess : idleGrey,
                        ),
                      ),
                      Text(
                        gpsReady ? 'Akurasi tinggi' : 'Menunggu sinyal...',
                        style: styleTextGrey(fontSize: 11),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Container(
              width: 1,
              height: 32,
              color: isDark ? Colors.white24 : Colors.grey.shade300),
          const SizedBox(width: 12),
          Expanded(
            child: Row(
              children: [
                Icon(
                  Icons.directions_car_filled_rounded,
                  size: 18,
                  color: gpsReady ? kPrimaryColor : Colors.grey,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Kendaraan Terhubung',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                          color: gpsReady ? kPrimaryColor : idleGrey,
                        ),
                      ),
                      Text('Siap memantau emisi',
                          style: styleTextGrey(fontSize: 11)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTipCard() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: kPrimaryColor.withAlpha(15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
                color: kPrimaryColor.withAlpha(30),
                borderRadius: BorderRadius.circular(8)),
            child:
                const Icon(Icons.eco_outlined, size: 18, color: kPrimaryColor),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_insightTitle,
                    style: styleTextPrimary(weight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(
                  _insightDescription,
                  style: styleTextGrey(fontSize: 12),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: kPrimaryColor),
        ],
      ),
    );
  }

  Color _trafficColor(String? condition) {
    switch (condition) {
      case 'Macet Parah':
        return colorDanger;
      case 'Macet Sedang':
        return Colors.orange;
      case 'Macet Rendah':
        return Colors.amber.shade800;
      default:
        return colorSuccess;
    }
  }
}
