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
    final isDark = ThemeCubit.isDarkActive;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 24),
        Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: isDark ? kPrimaryColor.withAlpha(220) : Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        Card(
          color: isDark ? const Color(0xFF14162A) : Colors.white,
          shadowColor: isDark ? Colors.transparent : Colors.black38,
          shape: isDark
              ? RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: Colors.white.withAlpha(20)),
                )
              : null,
          child: child,
        )
      ],
    );
  }
}
