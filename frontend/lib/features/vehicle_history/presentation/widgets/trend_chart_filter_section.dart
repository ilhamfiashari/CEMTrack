// ignore_for_file: deprecated_member_use

import 'dart:math' as math;

import 'package:smart_emission_tracker/features/vehicle_history/presentation/bloc/vehicle_history_event.dart';
import 'package:smart_emission_tracker/imports.dart';
import '../../domain/entities/vehicle_history_summary_entity.dart';
import '../bloc/vehicle_history_bloc.dart';
import '../bloc/vehicle_history_state.dart';

class TrendChartFilterSection extends StatefulWidget {
  final TrendChartEntity trendChart;
  final Function() onFilterChanged;

  const TrendChartFilterSection({
    super.key,
    required this.trendChart,
    required this.onFilterChanged,
  });

  @override
  State<TrendChartFilterSection> createState() =>
      _TrendChartFilterSectionState();
}

class _TrendChartFilterSectionState extends State<TrendChartFilterSection> {
  // Hanya diisi kalau pengguna secara eksplisit memilih rentang lewat date
  // picker. Selama masih null, tidak dikirim ke backend supaya backend
  // memakai rentang default pintar sesuai periode (4 minggu/6 bulan/3
  // tahun terakhir) - sebelumnya kedua field ini selalu di-set ke
  // DateTime.now() di initState, sehingga request selalu membawa
  // start_date=end_date=hari ini dan menimpa default backend, membuat
  // grafik tren tampak kosong padahal kendaraan punya data emisi.
  DateTime? _customStartDate;
  DateTime? _customEndDate;

  String _selectedPeriod = 'weekly';
  int? _touchedIndex;

  final List<Color> gasColors = const [
    Color(0xFF4CAF50), // CO2
    Color(0xFF2196F3), // CH4
    Color(0xFF7E57C2), // N2O
  ];

  @override
  void initState() {
    _handleOnFilterChange();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = ThemeCubit.isDarkActive;
    final textColor = isDark ? Colors.white : const Color(0xFF1E232C);
    final borderColor = isDark ? Colors.white24 : Colors.black12;
    final surfaceColor = isDark ? const Color(0xFF14162A) : Colors.white;

    return BlocBuilder<VehicleHistoryBloc, VehicleHistoryState>(
      builder: (context, state) {
        return Stack(
          children: [
            Column(
              children: [
                Row(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        border: Border.all(width: 1, color: borderColor),
                        borderRadius: BorderRadius.circular(8),
                        color: surfaceColor,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _buildFilterChip(
                            label: l10n.adminPeriodTabWeek,
                            value: 'weekly',
                          ),
                          _buildFilterChip(
                            label: l10n.adminPeriodTabMonth,
                            value: 'monthly',
                          ),
                          _buildFilterChip(
                            label: l10n.adminPeriodTabYear,
                            value: 'yearly',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: InkWell(
                        onTap: _pickRangeDate,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(width: 1, color: borderColor),
                            borderRadius: BorderRadius.circular(8),
                            color: surfaceColor,
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.date_range_outlined,
                                  size: 14, color: textColor),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  _customStartDate != null &&
                                          _customEndDate != null
                                      ? '${UtilsDate.formatFromDate(date: _customStartDate!, pattern: 'dd/MM/yy')} - '
                                          '${UtilsDate.formatFromDate(date: _customEndDate!, pattern: 'dd/MM/yy')}'
                                      : _defaultRangeLabel(l10n),
                                  style:
                                      TextStyle(fontSize: 12, color: textColor),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding:
                      const EdgeInsets.only(left: 16, right: 16, bottom: 16),
                  decoration: BoxDecoration(
                    color: surfaceColor,
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: isDark
                        ? null
                        : [
                            BoxShadow(
                              color: Colors.black.withOpacity(.04),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 16),
                      _buildLegend(l10n),
                      const SizedBox(height: 20),
                      _buildStackedChart(l10n),
                    ],
                  ),
                ),
              ],
            ),
            Visibility(
                visible: state.isLoading,
                child: Container(
                  width: MediaQuery.of(context).size.width,
                  height: 346,
                  color: Colors.grey.withAlpha(50),
                ))
          ],
        );
      },
    );
  }

  Widget _buildFilterChip({
    required String label,
    required String value,
  }) {
    final selected = _selectedPeriod == value;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedPeriod = value;
        });

        _handleOnFilterChange();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 6,
        ),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF2336D6) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: selected
                ? Colors.white
                : (ThemeCubit.isDarkActive
                    ? Colors.white60
                    : const Color(0xFF6B7280)),
          ),
        ),
      ),
    );
  }

  Widget _buildLegend(AppLocalizations l10n) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.trending_up_rounded,
            size: 18, color: Color(0xFF2336D6)),
        const SizedBox(width: 8),
        Text(
          l10n.vehicleEmissionTrendTitle,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: ThemeCubit.isDarkActive
                ? Colors.white
                : const Color(0xFF1E232C),
          ),
        ),
        const Spacer(),
        _legendItem(
          'CO₂',
          gasColors[0],
        ),
        const SizedBox(width: 14),
        _legendItem(
          'CH₄',
          gasColors[1],
        ),
        const SizedBox(width: 14),
        _legendItem(
          'N₂O',
          gasColors[2],
        ),
      ],
    );
  }

  Widget _legendItem(
    String label,
    Color color,
  ) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: ThemeCubit.isDarkActive
                ? Colors.white60
                : const Color(0xFF6B7280),
          ),
        ),
      ],
    );
  }

  Widget _buildStackedChart(AppLocalizations l10n) {
    const chartHeight = 180.0;

    final data = widget.trendChart.data;
    final isDark = ThemeCubit.isDarkActive;
    final textColor = isDark ? Colors.white : const Color(0xFF1E232C);
    final greyColor = isDark ? Colors.white60 : Colors.grey;
    final borderColor = isDark ? Colors.white24 : Colors.grey.shade300;

    if (data.isEmpty) {
      return SizedBox(
        height: chartHeight,
        child: Center(
          child: Text(
            l10n.vehicleNoEmissionDataYet,
            style: TextStyle(
              color: greyColor,
            ),
          ),
        ),
      );
    }

    double highestTotal = 0;

    for (final item in data) {
      if (item.total > highestTotal) {
        highestTotal = item.total;
      }
    }

    if (highestTotal <= 0) {
      highestTotal = 1;
    }

    final maxY = highestTotal * 1.15;
    final factor = chartHeight / maxY;

    final intervals = [
      maxY,
      maxY * .66,
      maxY * .33,
      0.0,
    ];

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 36,
          height: chartHeight,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: intervals
                .map(
                  (e) => Text(
                    _formatValue(e),
                    style: TextStyle(
                      fontSize: 10,
                      color: greyColor,
                    ),
                  ),
                )
                .toList(),
          ),
        ),
        Expanded(
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.only(bottom: 4),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: borderColor,
                    ),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: data.asMap().entries.map((entry) {
                    final columnIndex = entry.key;
                    final item = entry.value;
                    final isTouched = _touchedIndex == columnIndex;

                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _touchedIndex = isTouched ? null : columnIndex;
                        });
                      },
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _formatValue(item.total),
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: textColor,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            width: 50,
                            height: chartHeight,
                            clipBehavior: Clip.antiAlias,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(4),
                              border: isTouched
                                  ? Border.all(
                                      color: const Color(0xFF2336D6),
                                      width: 2,
                                    )
                                  : null,
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: List.generate(
                                item.breakdown.length,
                                (index) {
                                  final value = item.breakdown[index];

                                  // Beberapa gas (terutama N2O) nilainya jauh
                                  // lebih kecil dari yang lain sehingga tinggi
                                  // hasil kali factor bisa membulat ke ~0px
                                  // dan warnanya jadi tidak kelihatan sama
                                  // sekali di grafik - beri tinggi minimum
                                  // supaya tetap ada sedikit warna yang
                                  // terlihat selama nilainya tidak nol.
                                  final rawHeight = value * factor;
                                  final height = value > 0
                                      ? math.max(rawHeight, 3.0)
                                      : 0.0;

                                  return _buildSegment(
                                    value: value,
                                    height: height,
                                    color: gasColors[index],
                                  );
                                },
                              ).reversed.toList(),
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: data
                    .map(
                      (e) => SizedBox(
                        width: 60,
                        child: Text(
                          e.label,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 10,
                            color: greyColor,
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
              if (_touchedIndex != null && _touchedIndex! < data.length) ...[
                const SizedBox(height: 12),
                _buildTouchedDetail(l10n, data[_touchedIndex!]),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTouchedDetail(AppLocalizations l10n, TrendChartItemEntity item) {
    const gasLabels = ['CO₂', 'CH₄', 'N₂O'];
    final isDark = ThemeCubit.isDarkActive;
    final textColor = isDark ? Colors.white : const Color(0xFF111827);
    final greyColor = isDark ? Colors.white60 : const Color(0xFF6B7280);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1B1D33) : const Color(0xFFF5F7FB),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFF2336D6).withOpacity(.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            item.label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          const SizedBox(height: 8),
          ...List.generate(item.breakdown.length, (index) {
            final label = index < gasLabels.length
                ? gasLabels[index]
                : l10n.vehicleGasFallbackLabel(index + 1);
            final color =
                index < gasColors.length ? gasColors[index] : Colors.grey;

            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration:
                        BoxDecoration(color: color, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    label,
                    style: TextStyle(fontSize: 11, color: greyColor),
                  ),
                  const Spacer(),
                  Text(
                    '${_formatValue(item.breakdown[index])} g',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: textColor,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildSegment({
    required double value,
    required double height,
    required Color color,
  }) {
    final showText = height > 18;

    return Container(
      width: double.infinity,
      height: height,
      color: color,
      child: Center(
        child: showText
            ? Text(
                _formatValue(value),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 8,
                  fontWeight: FontWeight.w600,
                ),
              )
            : const SizedBox.shrink(),
      ),
    );
  }

  /// Format nilai emisi dengan presisi dinamis berdasarkan magnitude,
  /// supaya nilai kecil (mis. 0.01) tidak semuanya jadi "0.0".
  String _formatValue(double value) {
    if (value == 0) return '0.0';
    if (value.abs() < 0.01) return value.toStringAsFixed(4);
    if (value.abs() < 1) return value.toStringAsFixed(3);
    return value.toStringAsFixed(1);
  }

  /// Label rentang default yang dipakai backend saat start_date/end_date
  /// tidak dikirim (lihat ChemTrackingController::getVehicleHistorySummary).
  String _defaultRangeLabel(AppLocalizations l10n) {
    switch (_selectedPeriod) {
      case 'monthly':
        return l10n.vehicleLast6MonthsLabel;
      case 'yearly':
        return l10n.vehicleLast3YearsLabel;
      default:
        return l10n.vehicleLast4WeeksLabel;
    }
  }

  _handleOnFilterChange() async {
    context.read<VehicleHistoryBloc>().add(
          VehicleHistoryEvent.setFilter(
            period: _selectedPeriod,
            startDate: _customStartDate != null
                ? UtilsDate.formatFromDate(
                    date: _customStartDate!,
                    pattern: 'yyyy-MM-dd',
                  )
                : null,
            endDate: _customEndDate != null
                ? UtilsDate.formatFromDate(
                    date: _customEndDate!,
                    pattern: 'yyyy-MM-dd',
                  )
                : null,
          ),
        );

    await Future.delayed(const Duration(milliseconds: 100));
    widget.onFilterChanged();
  }

  _pickRangeDate() async {
    final dates = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2026),
      lastDate: DateTime.now(),
      currentDate: DateTime.now(),
    );

    if (dates == null) return;

    _customStartDate = dates.start;
    _customEndDate = dates.end;

    setState(() {});
    _handleOnFilterChange();
  }
}
