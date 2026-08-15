import 'package:smart_emission_tracker/imports.dart';

class InputVehicleItemWidget extends StatelessWidget {
  final String title;
  final String subtitle;

  const InputVehicleItemWidget({
    super.key,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: colorWhite,
      shadowColor: Colors.black12,
      elevation: 6,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadiusGeometry.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsetsGeometry.all(16),
        child: Column(
          children: [
            Text(
              title,
              style: styleTextBlack(fontSize: 12),
            ),
            Text(
              subtitle,
              style: styleTextBlue(weight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
