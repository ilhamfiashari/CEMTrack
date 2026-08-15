import 'package:smart_emission_tracker/imports.dart';

class HistoryCard extends StatelessWidget {
  final Widget child;

  const HistoryCard({super.key, required this.child});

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
        child: child,
      ),
    );
  }
}
