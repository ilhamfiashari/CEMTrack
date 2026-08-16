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
    final isDark = ThemeCubit.isDarkActive;
    final textColor = isDark ? Colors.white : const Color(0xFF1E232C);
    final greyColor = isDark ? Colors.white60 : Colors.grey;

    return Card(
      color: isDark ? const Color(0xFF14162A) : colorWhite,
      shadowColor: isDark ? Colors.transparent : Colors.black12,
      elevation: isDark ? 0 : 6,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadiusGeometry.circular(8),
        side: isDark
            ? BorderSide(color: Colors.white.withAlpha(20))
            : BorderSide.none,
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
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: textColor),
                        ),
                        Text(
                          subtitle,
                          style: TextStyle(fontSize: 10, color: greyColor),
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
