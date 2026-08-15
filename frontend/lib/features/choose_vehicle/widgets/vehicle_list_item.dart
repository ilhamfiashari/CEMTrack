import 'package:smart_emission_tracker/imports.dart';

class VehicleListItem extends StatelessWidget {
  final IconData icon;
  final String label;

  const VehicleListItem({
    super.key,
    required this.icon,
    required this.label,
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
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: kSecondaryColor,
              ),
              child: Icon(
                icon,
                color: colorWhite,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: styleTextBlack(),
            )
          ],
        ),
      ),
    );
  }
}
