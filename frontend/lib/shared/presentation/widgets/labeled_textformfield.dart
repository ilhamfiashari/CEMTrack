import 'package:flutter/services.dart';
import 'package:smart_emission_tracker/imports.dart';

class LabeledTextformfield extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String? hint;
  final Widget? trailing;
  final bool? obscure;
  final TextStyle? textStyle;
  final TextStyle? labelStyle;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final Function(String)? onChange;
  final List<TextInputFormatter>? inputFormatters;

  const LabeledTextformfield(
      {super.key,
      required this.label,
      required this.controller,
      this.hint,
      this.trailing,
      this.obscure,
      this.textStyle,
      this.labelStyle,
      this.keyboardType,
      this.validator,
      this.onChange,
      this.inputFormatters});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: labelStyle ??
              styleTextBlack(fontSize: 12, weight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          style: textStyle ?? styleTextBlack(),
          obscureText: obscure ?? false,
          validator: validator,
          onChanged: onChange,
          inputFormatters: inputFormatters,
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            suffix: trailing,
            contentPadding: const EdgeInsets.all(12),
            isDense: true,
            hintText: hint,
            hintStyle: styleTextGrey(fontSize: 12),
          ),
        ),
      ],
    );
  }
}
