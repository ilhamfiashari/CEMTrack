import 'package:smart_emission_tracker/imports.dart';

//NOTES: Class widget untuk background gradient
class BgWidgets extends StatelessWidget {
  final double? width;
  final double? height;

  const BgWidgets({super.key, this.width, this.height});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width ?? double.infinity,
      height: height ?? double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF6A82FB),
            Color(0xFF533E9E),
          ],
          stops: [0.0, 1.0],
        ),
      ),
    );
  }
}
