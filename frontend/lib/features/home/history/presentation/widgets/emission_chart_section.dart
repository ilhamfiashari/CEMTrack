import 'package:smart_emission_tracker/features/home/history/presentation/bloc/history_event.dart';

import '../../../../../imports.dart';
import '../../domain/entities/history_recap_entity.dart';
import '../bloc/history_bloc.dart';
import '../bloc/history_state.dart';

class EmissionChartSection extends StatefulWidget {
  const EmissionChartSection({super.key});

  @override
  State<EmissionChartSection> createState() => _EmissionChartSectionState();
}

class _EmissionChartSectionState extends State<EmissionChartSection> {
  final List<Color> defaultPalette = [
    Colors.green.shade600, // Kendaraan 1 (Paling bawah)
    Colors.blue.shade600, // Kendaraan 2 (Tengah)
    Colors.indigo.shade900, // Kendaraan 3 (Atas)
    Colors.amber.shade700, // Kendaraan 4
    Colors.purple.shade600, // Kendaraan 5
  ];

  final _periods = <Map<String, dynamic>>[
    {'value': 'weekly', 'name': 'Mingguan'},
    {'value': 'monthly', 'name': 'Bulanan'},
    {'value': 'yearly', 'name': 'Tahunan'},
  ];

  final _vehicles = <Map<String, dynamic>>[];

  String _selectedPeriod = 'weekly';
  String _selectedVehicle = 'all';

  /// Index kolom yang sedang ditap per chart (key: 'co2'/'ch4'/'n2o').
  final Map<String, int?> _touchedIndexByChart = {};

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeCubit.isDarkActive;
    final textColor = isDark ? Colors.white : const Color(0xFF1E232C);

    return BlocBuilder<HistoryBloc, HistoryState>(
      builder: (context, state) {
        _setDropdownVehicles(state: state);

        final vehicleNames = (state.trends?.co2.first.breakdown ?? [])
            .map((e) => '${e.vehicleName} (${e.fuelType})')
            .toList();

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF14162A) : Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: state.isLoading && state.vehicles == null
              ? const Center(
                  child: CircularProgressIndicator(),
                )
              : Skeletonizer(
                  enabled: state.isLoading,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header Section: Title & Dropdowns
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: const Color(0xFF3B14B7),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Icon(Icons.bar_chart,
                                color: Colors.white, size: 16),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Tren Emisi',
                            style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: textColor),
                          ),
                          const Spacer(),
                          _buildDropdownFilter(
                            selectedValue: _selectedPeriod,
                            values: _periods,
                            isPeriod: true,
                          ),
                          const SizedBox(width: 6),
                          _buildDropdownFilter(
                            selectedValue: _selectedVehicle,
                            values: _vehicles,
                            isPeriod: false,
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Chart Legends
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          ...(state.trends?.co2.first.breakdown ?? []).map(
                            (e) {
                              final index =
                                  state.trends!.co2.first.breakdown.indexOf(e);

                              return Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 6),
                                child: _buildLegendItem(
                                  '${e.vehicleName} ' '(${e.fuelType})',
                                  defaultPalette[index],
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      _buildChartGroupTitle('CO₂ (g)'),
                      const SizedBox(height: 12),
                      _buildCustomStackedChart(
                        chartId: 'co2',
                        vehicleNames: vehicleNames,
                        label: (state.trends?.co2 ?? [])
                            .map(
                              (e) => e.label,
                            )
                            .toList(),
                        weeksData: [
                          ...(state.trends?.co2 ?? []).map(
                            (e) => _getTrendValue(data: e),
                          )
                        ],
                      ),
                      const SizedBox(height: 24),

                      // 2. Chart untuk CH4 (g) - PERBAIKAN: Diubah menjadi dinamis dari API
                      _buildChartGroupTitle('CH₄ (g)'),
                      const SizedBox(height: 12),
                      _buildCustomStackedChart(
                        chartId: 'ch4',
                        vehicleNames: vehicleNames,
                        label: (state.trends?.co2 ?? [])
                            .map(
                              (e) => e.label,
                            )
                            .toList(),
                        weeksData: [
                          ...(state.trends?.ch4 ?? []).map(
                            (e) => _getTrendValue(data: e),
                          )
                        ],
                      ),
                      const SizedBox(height: 24),

                      // 3. Chart untuk N2O (g) - PERBAIKAN: Diubah menjadi dinamis dari API
                      _buildChartGroupTitle('N₂O (g)'),
                      const SizedBox(height: 12),
                      _buildCustomStackedChart(
                        chartId: 'n2o',
                        vehicleNames: vehicleNames,
                        label: (state.trends?.co2 ?? [])
                            .map(
                              (e) => e.label,
                            )
                            .toList(),
                        weeksData: [
                          ...(state.trends?.n2o ?? []).map(
                            (e) => _getTrendValue(data: e),
                          )
                        ],
                      ),
                      const SizedBox(height: 24),

                      // 4. Chart untuk Jarak (km) - stacked per kendaraan
                      _buildChartGroupTitle('Jarak (km)'),
                      const SizedBox(height: 12),
                      _buildCustomStackedChart(
                        chartId: 'distance',
                        vehicleNames: vehicleNames,
                        unit: 'km',
                        label: (state.trends?.co2 ?? [])
                            .map(
                              (e) => e.label,
                            )
                            .toList(),
                        weeksData: [
                          ...(state.trends?.distance ?? []).map(
                            (e) => _getTrendValue(data: e),
                          )
                        ],
                      ),
                      const SizedBox(height: 24),

                      // 5. Chart untuk Kecepatan rata-rata (km/jam) - stacked
                      // per kendaraan. Catatan: setiap segmen adalah
                      // kecepatan rata-rata kendaraan tsb di periode itu,
                      // jadi tinggi total batang = jumlah kecepatan
                      // rata-rata semua kendaraan (bukan kecepatan
                      // gabungan) - dipertahankan sengaja supaya bentuk
                      // grafiknya konsisten dengan chart lain di section
                      // ini (stacked bar per kendaraan).
                      _buildChartGroupTitle('Kecepatan Rata-rata (km/jam)'),
                      const SizedBox(height: 12),
                      _buildCustomStackedChart(
                        chartId: 'avg_speed',
                        vehicleNames: vehicleNames,
                        unit: 'km/jam',
                        label: (state.trends?.co2 ?? [])
                            .map(
                              (e) => e.label,
                            )
                            .toList(),
                        weeksData: [
                          ...(state.trends?.avgSpeed ?? []).map(
                            (e) => _getTrendValue(data: e),
                          )
                        ],
                      ),
                      const SizedBox(height: 24),

                      // 6. Chart untuk Efisiensi Kendaraan (skor 1-5) -
                      // stacked per kendaraan. Skor dihitung backend dari
                      // g CO2e/km, diadaptasi dari band label CO2 UE/UK
                      // VCA (Directive 1999/94/EC): band A (<100 g/km) =
                      // skor 5 (paling efisien) s.d. band G (>225 g/km) =
                      // skor 1. Skor 0 berarti belum ada data jarak di
                      // periode tsb, bukan efisiensi buruk.
                      _buildChartGroupTitle('Efisiensi Kendaraan (skor 1-5)'),
                      const SizedBox(height: 12),
                      _buildCustomStackedChart(
                        chartId: 'efficiency_score',
                        vehicleNames: vehicleNames,
                        unit: '',
                        label: (state.trends?.co2 ?? [])
                            .map(
                              (e) => e.label,
                            )
                            .toList(),
                        weeksData: [
                          ...(state.trends?.efficiencyScore ?? []).map(
                            (e) => _getTrendValue(data: e),
                          )
                        ],
                      ),
                    ],
                  ),
                ),
        );
      },
    );
  }

  /// Menampilkan lebih banyak angka desimal untuk nilai yang sangat kecil
  /// (emisi biasanya dalam skala 0,0x-0,0xxx gram), supaya tidak semuanya
  /// terbulatkan menjadi "0.0" seperti sebelumnya.
  String _formatValue(double value) {
    if (value == 0) return '0.0';
    if (value >= 100) return value.toStringAsFixed(0);
    if (value >= 1) return value.toStringAsFixed(1);
    if (value >= 0.1) return value.toStringAsFixed(2);
    if (value >= 0.01) return value.toStringAsFixed(3);
    return value.toStringAsFixed(4);
  }

  List<double> _getTrendValue({required TrendItemEntity data}) {
    final values = <double>[];

    for (var element in data.breakdown) {
      values.add(element.value);
    }

    values.add(data.total);

    return values;
  }

  Widget _buildDropdownFilter({
    required String selectedValue,
    required List<Map<String, dynamic>> values,
    required bool isPeriod,
  }) {
    final isDark = ThemeCubit.isDarkActive;
    final textColor = isDark ? Colors.white : const Color(0xFF1E232C);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1B1D33) : Colors.grey.shade100,
        borderRadius: BorderRadius.circular(6),
        border:
            Border.all(color: isDark ? Colors.white24 : Colors.grey.shade300),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton(
          value: selectedValue,
          padding: EdgeInsets.zero,
          isDense: true,
          dropdownColor: isDark ? const Color(0xFF14162A) : null,
          style: TextStyle(fontSize: 12, color: textColor),
          items: values
              .map(
                (e) => DropdownMenuItem<String>(
                    value: e['value'], child: Text(e['name'])),
              )
              .toList(),
          onChanged: (value) {
            if (value == null) return;

            if (isPeriod) {
              _selectedPeriod = value;
            } else {
              _selectedVehicle = value;
            }

            setState(() {});

            context.read<HistoryBloc>().add(
                  HistoryEvent.filterTrend(
                      period: _selectedPeriod, vehicleId: _selectedVehicle),
                );
          },
        ),
      ),
    );
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(label,
            style: TextStyle(
                fontSize: 8,
                color:
                    ThemeCubit.isDarkActive ? Colors.white60 : Colors.black45)),
      ],
    );
  }

  Widget _buildChartGroupTitle(String title) {
    return Text(
      title,
      style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: ThemeCubit.isDarkActive
              ? const Color(0xFF7C9BFF)
              : const Color(0xFF0A369D)),
    );
  }

// Metode kustom untuk merender Grafik Batang Akurat dengan Angka di Dalam Batang (Bebas Overflow)
  Widget _buildCustomStackedChart({
    required String chartId,
    required List<String> vehicleNames,
    required List<List<dynamic>> weeksData,
    required List<String> label,
    String unit = 'g',
  }) {
    const double chartHeight =
        150.0; // Hanya digunakan sebagai acuan tinggi maksimum batang

    final isDark = ThemeCubit.isDarkActive;
    final textColor = isDark ? Colors.white : const Color(0xFF1E232C);
    final greyColor = isDark ? Colors.white60 : Colors.grey.shade600;
    final borderColor = isDark ? Colors.white24 : Colors.grey.shade300;

    // 1. PENGAMAN JIKA DATA KOSONG
    if (weeksData.isEmpty) {
      return SizedBox(
        height: chartHeight,
        child: Center(
          child: Text(
            'Tidak ada data emisi',
            style: TextStyle(fontSize: 12, color: greyColor),
          ),
        ),
      );
    }

    // 2. HITUNG MAX Y SECARA OTOMATIS DARI DATA
    double highestTotal = 0.0;
    for (var week in weeksData) {
      if (week.length > 1) {
        // Ambil semua elemen angka emisi (kecuali elemen terakhir yang merupakan String totalLabel)
        final List<dynamic> emissions = week.take(week.length - 1).toList();
        final double totalWeek = emissions.fold(0.0, (sum, item) {
          final double val = double.tryParse(item.toString()) ?? 0.0;
          return sum + val;
        });
        if (totalWeek > highestTotal) {
          highestTotal = totalWeek;
        }
      }
    }

    // Jika semua data 0, set default ke 1.0 agar tidak division by zero
    if (highestTotal == 0) highestTotal = 1.0;

    // Bulatkan maxY dengan ruang aman 15% di atasnya agar label total tidak menempel ke atas plafon chart
    final double maxY = highestTotal * 1.15;
    final double factor = chartHeight / maxY;

    // 3. GENERATE LABEL INTERVAL SUMBU Y SEGERA SECARA OTOMATIS
    final List<double> numericIntervals = [maxY, maxY * 0.66, maxY * 0.33, 0.0];
    final List<String> intervals =
        numericIntervals.map(_formatValue).toList();

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Sumbu Y (Label Skala Angka Kiri) - Diberi padding atas agar sejajar dengan tinggi bar asli
        Padding(
          padding: const EdgeInsets.only(top: 14.0),
          child: SizedBox(
            height: chartHeight,
            width: 40, // Lebar aman untuk angka ribuan maupun desimal kecil
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: intervals
                  .map((val) => Text(
                        val,
                        style: TextStyle(fontSize: 9, color: greyColor),
                      ))
                  .toList(),
            ),
          ),
        ),

        // Area Utama Grafik Batang
        Expanded(
          child: Column(
            children: [
              // Container ini dilepas height-nya agar text total di atas bebas mengembang
              Container(
                padding: const EdgeInsets.only(bottom: 2),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: borderColor, width: 1),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: List.generate(weeksData.length, (index) {
                    final data = weeksData[index];
                    final List<dynamic> emissionValues =
                        data.take(data.length - 1).toList();
                    final String totalLabel = data.last.toString();
                    final isTouched = _touchedIndexByChart[chartId] == index;

                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _touchedIndexByChart[chartId] =
                              isTouched ? null : index;
                        });
                      },
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Nilai Total di Atas Batang
                          Text(
                            totalLabel,
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                              color: textColor,
                            ),
                          ),
                          const SizedBox(height: 4),

                          // Batang Bertumpuk (Stacked Core) - height dikunci di sini agar kalkulasi factor presisi
                          Container(
                            width: 42,
                            height: chartHeight,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(2),
                              border: isTouched
                                  ? Border.all(
                                      color: const Color(0xFF3B14B7),
                                      width: 2,
                                    )
                                  : null,
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.end,
                              mainAxisSize: MainAxisSize.min,
                              children: List.generate(emissionValues.length,
                                  (vIndex) {
                                final double element = double.tryParse(
                                        emissionValues[vIndex].toString()) ??
                                    0.0;

                                final double segmentHeight = element * factor;

                                final Color segmentColor =
                                    vIndex < defaultPalette.length
                                        ? defaultPalette[vIndex]
                                        : Colors.grey;

                                return _buildSegment(
                                  segmentHeight,
                                  unit.isEmpty
                                      ? _formatValue(element)
                                      : '${_formatValue(element)} $unit',
                                  segmentColor,
                                );
                              }).reversed.toList(),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ),
              ),

              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: label
                    .map(
                      (e) => SizedBox(
                        width: 50,
                        child: Center(
                          child: Text(
                            e,
                            style: TextStyle(fontSize: 9, color: greyColor),
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
              if (_touchedIndexByChart[chartId] != null &&
                  _touchedIndexByChart[chartId]! < weeksData.length) ...[
                const SizedBox(height: 12),
                _buildTouchedDetail(
                  periodLabel: label[_touchedIndexByChart[chartId]!],
                  values: weeksData[_touchedIndexByChart[chartId]!]
                      .take(
                          weeksData[_touchedIndexByChart[chartId]!].length - 1)
                      .toList(),
                  vehicleNames: vehicleNames,
                  unit: unit,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTouchedDetail({
    required String periodLabel,
    required List<dynamic> values,
    required List<String> vehicleNames,
    String unit = 'g',
  }) {
    final isDark = ThemeCubit.isDarkActive;
    final textColor = isDark ? Colors.white : Colors.black87;
    final greyColor = isDark ? Colors.white60 : Colors.black54;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1B1D33) : const Color(0xFFF5F7FB),
        borderRadius: BorderRadius.circular(10),
        border:
            Border.all(color: const Color(0xFF3B14B7).withValues(alpha: .2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            periodLabel,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          const SizedBox(height: 8),
          ...List.generate(values.length, (index) {
            final double value =
                double.tryParse(values[index].toString()) ?? 0.0;
            final label = index < vehicleNames.length
                ? vehicleNames[index]
                : 'Kendaraan ${index + 1}';
            final color = index < defaultPalette.length
                ? defaultPalette[index]
                : Colors.grey;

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
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 11, color: greyColor),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    unit.isEmpty
                        ? _formatValue(value)
                        : '${_formatValue(value)} $unit',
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

  // Builder Item Potongan Batang dengan Angka di Dalamnya
  Widget _buildSegment(double height, String label, Color color) {
    // Jika tinggi bar terlalu kecil (misal di bawah 12 unit), sembunyikan teks agar tidak meluber keluar box
    bool showText = height > 14;

    return Container(
      height: height,
      width: double.infinity,
      color: color,
      child: Center(
        child: showText
            ? Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 8,
                  fontWeight: FontWeight.w500,
                ),
              )
            : const SizedBox.shrink(),
      ),
    );
  }

  _setDropdownVehicles({required HistoryState state}) {
    _vehicles.clear();

    final vehicles = state.recap?.vehicles;
    vehicles?.forEach(
      (element) {
        _vehicles.add({
          'value': element.id.toString(),
          'name': element.vehicleName,
        });
      },
    );

    _vehicles.add({'value': 'all', 'name': 'Semua'});
  }
}
