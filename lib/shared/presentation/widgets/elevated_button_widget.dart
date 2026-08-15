import 'package:smart_emission_tracker/imports.dart';

class ElevatedButtonWidget extends StatelessWidget {
  final String label;
  final Function()? onTap;
  final bool? isLoading;
  final Color? bgColor;
  final Color? textColor;
  final Widget? leading;
  final EdgeInsets? padding;
  final double? fontSize;
  final Function()? onLongPress;
  final double borderRadius;

  const ElevatedButtonWidget({
    super.key,
    required this.label,
    required this.onTap,
    this.isLoading,
    this.bgColor,
    this.textColor,
    this.leading,
    this.padding,
    this.fontSize,
    this.onLongPress,
    this.borderRadius = 12,
  });

  @override
  Widget build(BuildContext context) {
    // Menentukan dekorasi gradasi
    final decoration = BoxDecoration(
      gradient: const LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [
          Color(0xFF6A82FB), // kPrimaryColor
          Color(0xFF533E9E), // kSecondaryColor
        ],
      ),
      borderRadius: BorderRadius.circular(borderRadius),
    );

    return Container(
      width:
          double.infinity, // Agar tombol memenuhi lebar parent jika diperlukan
      decoration: bgColor == null ? decoration : null,
      child: ElevatedButton(
        onPressed: onTap,
        onLongPress: onLongPress,
        style: ElevatedButton.styleFrom(
          // Buat background transparan agar gradasi Container terlihat
          backgroundColor: bgColor ?? Colors.transparent,
          shadowColor: Colors.transparent,
          padding: padding ?? const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius),
          ),
        ),
        child: (isLoading ?? false)
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  leading != null
                      ? Padding(
                          padding: const EdgeInsetsGeometry.only(right: 12),
                          child: leading,
                        )
                      : const SizedBox.shrink(),
                  Text(
                    label,
                    style: styleTextWhite(
                      weight: FontWeight.w600,
                    ).copyWith(
                        color: textColor ?? colorWhite,
                        fontSize: fontSize ?? 14),
                  ),
                ],
              ),
      ),
    );
  }
}
