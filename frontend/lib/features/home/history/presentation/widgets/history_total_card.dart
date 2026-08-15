import 'package:smart_emission_tracker/imports.dart';

import 'history_card.dart';

class HistoryTotalCard extends StatelessWidget {
  final String label;
  final double? petrolValue;
  final double? dieselValue;

  const HistoryTotalCard({
    super.key,
    required this.label,
    required this.petrolValue,
    required this.dieselValue,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      child: HistoryCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: styleTextBlack(
                weight: FontWeight.bold,
              ),
            ),
            Container(
              width: double.infinity,
              height: 1,
              color: Colors.black12,
              margin: const EdgeInsets.only(
                top: 4,
                bottom: 8,
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        'PETROL',
                        style: styleTextGreen(weight: FontWeight.w600),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        (petrolValue ?? 0).toStringAsFixed(2),
                        style: styleTextGreen(
                          weight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 1,
                  height: 56,
                  color: Colors.black12,
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                ),
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        'DIESEL',
                        style: styleTextPrimary(weight: FontWeight.w600),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        (dieselValue ?? 0).toStringAsFixed(2),
                        style: styleTextPrimary(
                          weight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}
