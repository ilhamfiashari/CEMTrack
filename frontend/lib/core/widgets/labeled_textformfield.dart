import '../../imports.dart';

class WidgetLabeledTextformfield extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final FocusNode? focusNode;
  final TextInputType inputType;
  final String? hint;
  final IconData? prefix;
  final IconData? suffix;
  final bool obscrureText;
  final bool readOnly;
  final Function()? onSuffixClick;
  final Function()? onTap;
  final Function(String?)? validator;

  const WidgetLabeledTextformfield({
    super.key,
    required this.label,
    required this.controller,
    this.focusNode,
    this.inputType = TextInputType.text,
    this.hint,
    this.prefix,
    this.suffix,
    this.obscrureText = false,
    this.readOnly = false,
    this.onSuffixClick,
    this.onTap,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: styleTextPrimary(fontSize: 12),
        ),
        const SizedBox(height: 8),
        Container(
          color: kPrimaryColor.withAlpha(50),
          child: TextFormField(
            controller: controller,
            keyboardType: inputType,
            obscureText: obscrureText,
            readOnly: readOnly,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: styleTextPrimary(fontSize: 12),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              border: InputBorder.none,
              prefixIcon: Icon(prefix),
              prefixIconColor: WidgetStateColor.resolveWith(
                (states) {
                  return states.contains(WidgetState.focused)
                      ? kPrimaryColor
                      : kPrimaryColor.withAlpha(204);
                },
              ),
              suffixIcon: InkWell(
                onTap: onSuffixClick,
                child: Icon(suffix),
              ),
              suffixIconColor: WidgetStateColor.resolveWith(
                (states) {
                  return states.contains(WidgetState.focused)
                      ? kPrimaryColor
                      : kPrimaryColor.withAlpha(204);
                },
              ),
            ),
            onTap: onTap,
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Field masih kosong';
              }

              if (validator != null) {
                return validator!(value);
              }

              return null;
            },
          ),
        ),
      ],
    );
  }
}
