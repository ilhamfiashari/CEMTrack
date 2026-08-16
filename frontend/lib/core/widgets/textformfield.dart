import '../../imports.dart';

class WidgetTextformfield extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode? focusNode;
  final TextInputType inputType;
  final String? hint;
  final String? label;
  final Widget? prefix;
  final Widget? suffix;
  final bool obscrureText;
  final bool readOnly;
  final bool mandatory;
  final int? maxLines;
  final Function()? onTap;
  final Function(String? value)? validator;
  final Function(String value)? onChanged;
  final Color? bgColor;
  final TextStyle? textStyle;
  final TextStyle? errorStyle;

  const WidgetTextformfield({
    super.key,
    required this.controller,
    this.focusNode,
    this.inputType = TextInputType.text,
    this.hint,
    this.label,
    this.prefix,
    this.suffix,
    this.obscrureText = false,
    this.readOnly = false,
    this.mandatory = false,
    this.maxLines,
    this.onTap,
    this.validator,
    this.onChanged,
    this.bgColor,
    this.textStyle,
    this.errorStyle,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: inputType,
      obscureText: obscrureText,
      readOnly: readOnly,
      maxLines: maxLines,
      // fillColor selalu putih (lihat bawah, tidak ada caller yang mengisi
      // bgColor) terlepas dari tema aktif - kalau style dibiarkan null di
      // dark mode, teks yang diketik ikut memakai warna teks tema (putih)
      // dan jadi tidak kelihatan di atas fill putih ini.
      style: textStyle ?? const TextStyle(color: Colors.black87),
      decoration: InputDecoration(
        filled: true,
        fillColor: bgColor ?? colorWhite,
        hintText: hint,
        label: label != null ? Text(label!, style: styleTextWhite()) : null,
        hintStyle: textStyle ?? styleTextPrimary(fontSize: 12),
        errorStyle: errorStyle,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: colorBlack),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: colorBlack),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: colorBlack),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: colorDanger),
        ),
        prefixIcon: prefix,
        prefixIconColor: WidgetStateColor.resolveWith((states) {
          return states.contains(WidgetState.focused)
              ? kPrimaryColor
              : kPrimaryColor.withAlpha(204);
        }),
        suffixIcon: suffix,
        suffixIconColor: WidgetStateColor.resolveWith((states) {
          return states.contains(WidgetState.focused)
              ? kPrimaryColor
              : kPrimaryColor.withAlpha(204);
        }),
      ),
      onTap: onTap,
      onChanged: onChanged,
      validator: (value) {
        if (mandatory && (value == null || value.isEmpty)) {
          return 'Field masih kosong';
        }

        if (validator != null) {
          return validator!(value);
        }

        return null;
      },
    );
  }
}
