import 'package:smart_emission_tracker/imports.dart';

class WeeklyCard extends StatelessWidget {
  final Color cardColor;
  final String value;
  final String label;
  final Widget icon;
  final bool isText;

  const WeeklyCard({
    super.key,
    required this.cardColor,
    required this.value,
    required this.label,
    required this.icon,
    this.isText = false,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        color: colorWhite,
        shadowColor: Colors.black12,
        elevation: 6,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadiusGeometry.circular(8),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsetsGeometry.all(12),
              child: Column(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: icon,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    value,
                    maxLines: 1,
                    style: styleTextBlack(weight: FontWeight.w600, fontSize: 20)
                        .copyWith(color: isText ? cardColor : colorBlack),
                  ),
                  Text(
                    label,
                    style: styleTextBlack(),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}
