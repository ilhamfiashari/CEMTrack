import 'package:smart_emission_tracker/imports.dart';

class VehicleWidget extends StatelessWidget {
  final IconData icon;
  final String vehicleName;
  final String subtitle;
  final String amount;
  final String percentage;

  const VehicleWidget({
    super.key,
    required this.icon,
    required this.vehicleName,
    required this.subtitle,
    required this.amount,
    required this.percentage,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: kSecondaryColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  icon,
                  color: colorWhite,
                  size: 20,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      vehicleName,
                      style: styleTextBlack(weight: FontWeight.w600),
                    ),
                    Text(
                      subtitle,
                      style: styleTextBlack(fontSize: 12),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                children: [
                  Text(
                    amount,
                    style: styleTextBlue(weight: FontWeight.w600),
                  ),
                  Text(
                    percentage,
                    style: styleTextBlack(fontSize: 12),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          LinearProgressIndicator(
            value: double.parse(percentage.replaceAll('%', '')) / 100,
            trackGap: 1,
            color: kSecondaryColor,
          )
        ],
      ),
    );
  }
}
