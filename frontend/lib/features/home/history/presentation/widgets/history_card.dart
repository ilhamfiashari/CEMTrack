import 'package:smart_emission_tracker/imports.dart';

class HistoryCard extends StatelessWidget {
  final Widget child;

  const HistoryCard({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeCubit.isDarkActive;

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
        child: child,
      ),
    );
  }
}
