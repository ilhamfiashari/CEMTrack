import '../../imports.dart';

class WidgetOutlinedButton extends StatelessWidget {
  final String label;
  final Function() onPressed;
  final double borderRadius;
  final double width;
  final EdgeInsets padding;
  final Color bgColor;
  final Color borderColor;
  final Color textColor;

  const WidgetOutlinedButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.borderRadius = 16,
    this.width = double.infinity,
    this.padding = const EdgeInsets.all(16),
    this.bgColor = Colors.transparent,
    this.borderColor = kPrimaryColor,
    this.textColor = kPrimaryColor,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: OutlinedButton(
        onPressed: onPressed,
        style: ButtonStyle(
          backgroundColor: WidgetStatePropertyAll(bgColor),
          side: WidgetStatePropertyAll(
            BorderSide(color: borderColor, width: 1, style: BorderStyle.solid),
          ),
          padding: WidgetStatePropertyAll(padding),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(borderRadius),
            ),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: kAppFontFamily,
            fontWeight: FontWeight.w700,
            color: textColor,
          ),
        ),
      ),
    );
  }
}
