import 'package:smart_emission_tracker/imports.dart';

class ProfileItemLeading extends StatelessWidget {
  final IconData icon;
  final Color color;

  const ProfileItemLeading({
    super.key,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withAlpha(25),
      ),
      child: Icon(icon, color: color),
    );
  }
}
