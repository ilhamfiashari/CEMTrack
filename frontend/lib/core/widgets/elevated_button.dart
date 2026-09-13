import '../../imports.dart';

class WidgetElevatedButton extends StatelessWidget {
  final String label;
  final Function() onPressed;
  final double borderRadius;
  final double width;
  final EdgeInsets padding;
  final Color bgColor;
  final bool isLoading;
  final TextStyle? labelStyle;
  final double? elevation;
  final Icon? prefix;
  final Function()? onLongPressed;

  const WidgetElevatedButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.borderRadius = 16,
    this.width = double.infinity,
    this.padding = const EdgeInsets.all(16),
    this.bgColor = kPrimaryColor,
    this.labelStyle,
    this.elevation,
    this.isLoading = false,
    this.prefix,
    this.onLongPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: ElevatedButton(
        onPressed: onPressed,
        onLongPress: onLongPressed,
        style: ButtonStyle(
          backgroundColor: WidgetStatePropertyAll(bgColor),
          padding: WidgetStatePropertyAll(padding),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(borderRadius),
            ),
          ),
          elevation: WidgetStatePropertyAll(elevation),
        ),
        child: isLoading
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(color: Colors.white),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  prefix != null
                      ? Padding(
                          padding: const EdgeInsets.only(right: 12),
                          child: prefix,
                        )
                      : const SizedBox.shrink(),
                  // Flexible+ellipsis - label panjang (mis. "Buka di Google
                  // Maps") sebelumnya bisa overflow di tombol sempit (mis.
                  // popup di HP), bukan menyusut/terpotong rapi.
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: labelStyle ??
                          styleTextBlack(weight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
