import 'package:smart_emission_tracker/imports.dart';

class ProfileCardWidget extends StatelessWidget {
  final String label;
  final Widget child;

  const ProfileCardWidget({
    super.key,
    required this.label,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 24),
        Text(
          label,
          style: styleTextBlack(weight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Card(
          color: Colors.white,
          shadowColor: Colors.black38,
          child: child,
        )
      ],
    );
  }
}
