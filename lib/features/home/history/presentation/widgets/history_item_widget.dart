import 'package:smart_emission_tracker/features/home/history/domain/entities/history_entity.dart';
import 'package:smart_emission_tracker/imports.dart';

class HistoryItemWidget extends StatelessWidget {
  final HistoryItemEntity item;
  const HistoryItemWidget({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    // Format waktu dari YYYY-MM-DD HH:MM:SS ke HH:MM
    String formatTime(String dateTime) {
      try {
        final dt = DateTime.parse(dateTime);
        return DateFormat('HH:mm').format(dt);
      } catch (e) {
        return dateTime;
      }
    }

    final startTime = formatTime(item.waktuMulai);
    final endTime = formatTime(item.waktuBerakhir);

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        onTap: () {},
        splashColor: kPrimaryColor,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: Colors.grey.shade50,
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$startTime - $endTime',
                      style: styleTextBlack(weight: FontWeight.w600),
                    ),
                    Text(
                      'Perjalanan', // Default label as logic for specific location not available
                      style: styleTextBlack(fontSize: 12),
                    ),
                    const Text(''),
                    Text(
                      '${item.duration}    ${item.trafficCondition}',
                      style: styleTextBlack(fontSize: 12),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${item.distance.toStringAsFixed(1)} km',
                    style: styleTextBlue(weight: FontWeight.w600),
                  ),
                  Text(
                    '${item.totalCo2.toStringAsFixed(2)}g CO2',
                    style: styleTextGreen(fontSize: 12),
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
