import 'package:smart_emission_tracker/imports.dart';

class SectionWidget extends StatelessWidget {
  final int no;
  final String title;
  final String subtitle;
  final Widget children;

  const SectionWidget({
    super.key,
    required this.no,
    required this.title,
    required this.subtitle,
    required this.children,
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
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(right: 16),
                  decoration: const BoxDecoration(
                      color: kPrimaryColor, shape: BoxShape.circle),
                  child: Text(
                    no.toString(),
                    style: styleTextWhite(fontSize: 12),
                  ),
                ),
                Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: styleTextBlack(
                              weight: FontWeight.bold, fontSize: 16),
                        ),
                        Text(
                          subtitle,
                          style: styleTextGrey(fontSize: 10),
                        ),
                      ]),
                ),
              ],
            ),
            const SizedBox(height: 16),
            children
          ],
        ),
      ),
    );
  }
}
