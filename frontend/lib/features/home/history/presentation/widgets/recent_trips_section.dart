import '../../../../../imports.dart';
import '../../../../trip_detail/presentation/trip_detail_dialog.dart';
import '../../domain/entities/history_recap_entity.dart';

/// Bagian "Riwayat Perjalanan" - 5 perjalanan terbaru pengguna (lintas
/// kendaraan) beserta nilai emisi CO2e per trip, dihitung backend di
/// ChemTrackingController::dailyRecap(). Ditampilkan paling bawah di layar
/// Rekap Emisi, setelah grafik tren.
class RecentTripsSection extends StatelessWidget {
  final List<RecentTripEntity> trips;

  const RecentTripsSection({super.key, required this.trips});

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeCubit.isDarkActive;
    final textColor = isDark ? Colors.white : const Color(0xFF1E232C);
    final cardColor = isDark ? const Color(0xFF14162A) : Colors.white;
    final borderColor = isDark ? Colors.white12 : Colors.grey.shade200;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.history_rounded, size: 20, color: kPrimaryColor),
            const SizedBox(width: 8),
            Text(
              'Riwayat Perjalanan',
              style: TextStyle(
                  fontWeight: FontWeight.w700, fontSize: 15, color: textColor),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (trips.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: borderColor),
            ),
            child: Text(
              'Belum ada perjalanan yang tercatat.',
              style: styleTextGrey(fontSize: 12),
            ),
          )
        else
          Container(
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: borderColor),
            ),
            child: Column(
              children: [
                for (var i = 0; i < trips.length; i++) ...[
                  if (i > 0) Divider(height: 1, color: borderColor),
                  _RecentTripTile(trip: trips[i]),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

class _RecentTripTile extends StatelessWidget {
  final RecentTripEntity trip;

  const _RecentTripTile({required this.trip});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _RouteDots(),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Lokasi asal & tujuan masing-masing dapat baris penuh
                // (bukan berdampingan dalam satu baris sempit) supaya nama
                // lokasi yang panjang bisa word-wrap dengan jelas, bukan
                // langsung kepotong "...".
                Text(
                  trip.startLocationName ?? '-',
                  style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                      color: ThemeCubit.isDarkActive
                          ? Colors.white
                          : const Color(0xFF1E232C)),
                ),
                const SizedBox(height: 2),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 2, right: 4),
                      child: Icon(Icons.arrow_downward,
                          size: 12, color: Colors.grey),
                    ),
                    Expanded(
                      child: Text(
                        trip.endLocationName ?? '-',
                        style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                            color: ThemeCubit.isDarkActive
                                ? Colors.white
                                : const Color(0xFF1E232C)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  trip.dateLabel,
                  style: styleTextGrey(fontSize: 10),
                ),
                const SizedBox(height: 2),
                Text(
                  '${trip.distanceKm.toStringAsFixed(1)} km  •  ${trip.durationMinutes} menit',
                  style: styleTextGrey(fontSize: 11),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    _GasValue(
                        label: 'CO₂',
                        color: colorSuccess,
                        valueGram: trip.co2Gram),
                    const SizedBox(width: 10),
                    _GasValue(
                        label: 'CH₄',
                        color: kSecondaryColor,
                        valueGram: trip.ch4Gram),
                    const SizedBox(width: 10),
                    _GasValue(
                        label: 'N₂O',
                        color: colorWarning,
                        valueGram: trip.n2oGram),
                    const Spacer(),
                    InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () =>
                          TripDetailDialog.show(context, tripId: trip.id),
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: kPrimaryColor.withAlpha(25),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.visibility_outlined,
                          size: 15,
                          color: kPrimaryColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GasValue extends StatelessWidget {
  final String label;
  final Color color;
  final double valueGram;

  const _GasValue(
      {required this.label, required this.color, required this.valueGram});

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: '$label ',
            style: TextStyle(
                fontSize: 10, fontWeight: FontWeight.w700, color: color),
          ),
          TextSpan(
            text: '${valueGram.toStringAsFixed(1)}g',
            style: TextStyle(
                fontSize: 10,
                color: ThemeCubit.isDarkActive
                    ? Colors.white60
                    : Colors.grey.shade600),
          ),
        ],
      ),
    );
  }
}

class _RouteDots extends StatelessWidget {
  const _RouteDots();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 3),
      child: Column(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: colorSuccess, width: 1.5),
            ),
          ),
          Container(
              width: 1.5,
              height: 20,
              color: ThemeCubit.isDarkActive
                  ? Colors.white24
                  : Colors.grey.shade300),
          Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: colorDanger,
            ),
          ),
        ],
      ),
    );
  }
}
