import 'package:flutter/services.dart';
import 'package:smart_emission_tracker/imports.dart';

import '../login/google_signin_button_stub.dart'
    if (dart.library.js_interop) '../login/google_signin_button_web.dart';
import 'auth_shell.dart';

/// Parts of the forms on [AuthShell]. Flat fills, one accent, a label above
/// every field; colours come from [AppPalette].

/// An address with any number of domain parts, such as `nama@kampus.ac.id`.
final authEmailPattern = RegExp(
  r"^[a-zA-Z0-9.!#$%&'*+\-/=?^_`{|}~]+@[a-zA-Z0-9-]+(\.[a-zA-Z0-9-]+)*\.[a-zA-Z]{2,}$",
);

String? validateAuthEmail(String? value, AppLocalizations l10n) {
  final email = value?.trim() ?? '';
  if (email.isEmpty) return l10n.authEmailRequired;
  if (!authEmailPattern.hasMatch(email)) return l10n.authEmailInvalidFormat;
  return null;
}

/// Whether a desktop window is too short for a comfortable [form] height.
bool _isShort(BuildContext context, double form) {
  final size = MediaQuery.sizeOf(context);
  return size.width >= AuthShell.wideBreakpoint && size.height < form;
}

/// Space between two fields: tighter when the window is short for the form.
double authFieldGap(BuildContext context, {bool long = false}) {
  if (long && _isShort(context, 820)) return 6;
  return _isShort(context, long ? 980 : 820) ? 10 : 18;
}

class AuthHeading extends StatelessWidget {
  const AuthHeading({super.key, required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: palette.ink,
            fontSize: 26,
            height: 1.2,
            fontWeight: FontWeight.w700,
            letterSpacing: -.5,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          subtitle.replaceAll('\n', ' '),
          style: TextStyle(color: palette.inkSoft, fontSize: 14.5, height: 1.5),
        ),
      ],
    );
  }
}

/// A labelled field. Password fields bring their own show/hide button.
class AuthField extends StatefulWidget {
  const AuthField({
    super.key,
    required this.label,
    required this.controller,
    required this.hint,
    required this.validator,
    this.password = false,
    this.keyboardType,
    this.autofillHints,
    this.textInputAction = TextInputAction.next,
    this.onChanged,
    this.onSubmitted,
    this.labelAction,
  });

  final String label;
  final TextEditingController controller;
  final String hint;
  final String? Function(String?) validator;
  final bool password;
  final TextInputType? keyboardType;
  final Iterable<String>? autofillHints;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onSubmitted;

  /// Stands at the end of the label row, e.g. "Lupa password?".
  final Widget? labelAction;

  @override
  State<AuthField> createState() => _AuthFieldState();
}

class _AuthFieldState extends State<AuthField> {
  bool _visible = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final palette = AppPalette.of(context);
    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppPalette.controlRadius),
          borderSide: BorderSide(color: color, width: width),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                widget.label,
                style: TextStyle(
                  color: palette.ink,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            if (widget.labelAction != null) widget.labelAction!,
          ],
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: widget.controller,
          validator: widget.validator,
          obscureText: widget.password && !_visible,
          keyboardType: widget.keyboardType,
          autofillHints: widget.autofillHints,
          textInputAction: widget.textInputAction,
          onChanged: widget.onChanged,
          onFieldSubmitted: widget.onSubmitted == null
              ? null
              : (_) => widget.onSubmitted!(),
          autovalidateMode: AutovalidateMode.onUnfocus,
          style: TextStyle(
            color: palette.ink,
            fontSize: 15,
            fontWeight: FontWeight.w500,
          ),
          decoration: InputDecoration(
            hintText: widget.hint,
            hintStyle: TextStyle(
              color: palette.inkFaint,
              fontSize: 14.5,
              fontWeight: FontWeight.w400,
            ),
            isDense: true,
            filled: true,
            fillColor: palette.ground,
            contentPadding: EdgeInsets.symmetric(
              horizontal: 14,
              vertical: _isShort(context, 820) ? 11 : 15,
            ),
            errorMaxLines: 2,
            border: border(palette.lineStrong),
            enabledBorder: border(palette.lineStrong),
            focusedBorder: border(palette.accent, 1.6),
            errorBorder: border(palette.danger),
            focusedErrorBorder: border(palette.danger, 1.6),
            suffixIconConstraints: const BoxConstraints(
              minWidth: 44,
              minHeight: 36,
            ),
            suffixIcon: widget.password
                ? IconButton(
                    tooltip: _visible
                        ? l10n.authHidePassword
                        : l10n.authShowPassword,
                    onPressed: () => setState(() => _visible = !_visible),
                    style: IconButton.styleFrom(
                      minimumSize: const Size(36, 36),
                      padding: EdgeInsets.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    icon: Icon(
                      _visible
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: palette.inkSoft,
                      size: 20,
                    ),
                  )
                : null,
          ),
        ),
      ],
    );
  }
}

class AuthPrimaryButton extends StatelessWidget {
  const AuthPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: FilledButton(
        onPressed: loading ? null : onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: palette.button,
          foregroundColor: Colors.white,
          disabledBackgroundColor: loading ? palette.button : palette.sunken,
          disabledForegroundColor: palette.inkFaint,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppPalette.controlRadius),
          ),
        ),
        child: loading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : Text(
                label,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
      ),
    );
  }
}

/// Google's own button on the web, a matching outlined one in the apps.
class AuthGoogleButton extends StatelessWidget {
  const AuthGoogleButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.signUp = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool signUp;

  @override
  Widget build(BuildContext context) {
    if (kIsWeb) {
      return SizedBox(
        width: double.infinity,
        height: 44,
        child: buildGoogleWebButton(signUp: signUp, label: label),
      );
    }
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: OutlinedButton(
        onPressed: onPressed,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset('assets/images/google.webp', height: 20),
            const SizedBox(width: 12),
            Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
          ],
        ),
      ),
    );
  }
}

class AuthDivider extends StatelessWidget {
  const AuthDivider({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final line = Expanded(child: Divider(color: palette.line, height: 1));
    return Row(
      children: [
        line,
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            label,
            style: TextStyle(color: palette.inkFaint, fontSize: 13),
          ),
        ),
        line,
      ],
    );
  }
}

/// A text link, with an optional question before it.
class AuthLink extends StatelessWidget {
  const AuthLink({
    super.key,
    required this.label,
    required this.onTap,
    this.question,
    this.icon,
  });

  final String label;
  final VoidCallback? onTap;
  final String? question;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (question != null)
          Text(
            question!,
            style: TextStyle(color: palette.inkSoft, fontSize: 14),
          ),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(6),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 17, color: palette.accent),
                  const SizedBox(width: 6),
                ],
                Text(
                  label,
                  style: TextStyle(
                    color: palette.accent,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Email, OTP, new password: which of the three steps this page is.
class ResetStepProgress extends StatelessWidget {
  const ResetStepProgress({super.key, required this.activeStep});

  final int activeStep;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final palette = AppPalette.of(context);
    final labels = [
      l10n.authEmailLabel,
      l10n.forgotPasswordStepVerifyOtp,
      l10n.forgotPasswordStepNewPassword,
    ];
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (index, label) in labels.indexed) ...[
          if (index > 0) const SizedBox(width: 8),
          Expanded(
            child: Semantics(
              selected: index + 1 == activeStep,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    key: ValueKey('reset-step-${index + 1}-bar'),
                    height: 4,
                    decoration: BoxDecoration(
                      color: index < activeStep ? palette.accent : palette.line,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    label,
                    key: ValueKey('reset-step-${index + 1}-label'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: index + 1 == activeStep
                          ? palette.ink
                          : palette.inkFaint,
                      fontSize: 12.5,
                      fontWeight: index + 1 == activeStep
                          ? FontWeight.w600
                          : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// What a new password must have, ticked off while it is typed.
class AuthPasswordRules extends StatelessWidget {
  const AuthPasswordRules({super.key, required this.password});

  final String password;

  static bool _isLong(String value) => value.length >= 8;
  static bool _hasBothCases(String value) =>
      value.contains(RegExp('[A-Z]')) && value.contains(RegExp('[a-z]'));
  static bool _hasDigitOrSymbol(String value) =>
      value.contains(RegExp('[^A-Za-z]'));

  static bool accepts(String value) =>
      _isLong(value) && _hasBothCases(value) && _hasDigitOrSymbol(value);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final palette = AppPalette.of(context);
    return Column(
      children: [
        for (final (label, valid) in [
          (l10n.authPasswordRuleMinLength, _isLong(password)),
          (l10n.registerPasswordCaseError, _hasBothCases(password)),
          (l10n.registerPasswordSymbolError, _hasDigitOrSymbol(password)),
        ])
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Row(
              children: [
                Icon(
                  valid ? Icons.check_rounded : Icons.remove_rounded,
                  size: 16,
                  color: valid ? palette.accent : palette.inkFaint,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 13,
                      color: valid ? palette.ink : palette.inkFaint,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// One box per digit, with one controller and focus node each.
///
/// A digit moves the cursor on, Backspace in an empty box moves it back, a new
/// digit replaces the one in the box, and a pasted code fills every box.
class AuthOtpInput extends StatefulWidget {
  const AuthOtpInput({
    super.key,
    required this.onChanged,
    this.length = 6,
    this.enabled = true,
    this.autofocus = false,
    this.firstBoxKey,
  });

  final ValueChanged<String> onChanged;
  final int length;
  final bool enabled;
  final bool autofocus;
  final Key? firstBoxKey;

  @override
  State<AuthOtpInput> createState() => _AuthOtpInputState();
}

class _AuthOtpInputState extends State<AuthOtpInput> {
  late final _controllers = List.generate(
    widget.length,
    (_) => TextEditingController(),
  );
  late final _nodes = List.generate(widget.length, (_) => FocusNode());
  late final _digits = List.filled(widget.length, '');

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    for (final node in _nodes) {
      node.dispose();
    }
    super.dispose();
  }

  void _set(int index, String digit) {
    _digits[index] = digit;
    if (_controllers[index].text == digit) return;
    _controllers[index].value = TextEditingValue(
      text: digit,
      selection: TextSelection.collapsed(offset: digit.length),
    );
  }

  void _handleChanged(int index, String raw) {
    if (raw.length <= 1) {
      _set(index, raw);
      if (raw.isNotEmpty) _focus(index + 1);
    } else if (raw.length == 2 && _digits[index].isNotEmpty) {
      // A digit typed into a filled box: the new one wins.
      final old = _digits[index];
      _set(index, raw[0] == old ? raw[1] : raw[0]);
      _focus(index + 1);
    } else {
      final start = raw.length >= widget.length ? 0 : index;
      var last = start;
      for (var i = 0; i < raw.length && start + i < widget.length; i++) {
        _set(last = start + i, raw[i]);
      }
      if (start != index && index > last) _set(index, '');
      _focus(last + 1);
    }
    widget.onChanged(_digits.join());
  }

  void _focus(int index) =>
      _nodes[index.clamp(0, widget.length - 1)].requestFocus();

  KeyEventResult _handleKey(int index, KeyEvent event) {
    if (event is! KeyDownEvent ||
        event.logicalKey != LogicalKeyboardKey.backspace ||
        _digits[index].isNotEmpty ||
        index == 0) {
      return KeyEventResult.ignored;
    }
    _set(index - 1, '');
    _focus(index - 1);
    widget.onChanged(_digits.join());
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppPalette.controlRadius),
          borderSide: BorderSide(color: color, width: width),
        );
    return Row(
      children: [
        for (var index = 0; index < widget.length; index++) ...[
          if (index > 0) const SizedBox(width: 8),
          Expanded(
            child: Focus(
              canRequestFocus: false,
              skipTraversal: true,
              onKeyEvent: (_, event) => _handleKey(index, event),
              child: TextField(
                key: index == 0 ? widget.firstBoxKey : null,
                autofocus: widget.autofocus && index == 0,
                controller: _controllers[index],
                focusNode: _nodes[index],
                enabled: widget.enabled,
                textAlign: TextAlign.center,
                keyboardType: TextInputType.number,
                autofillHints: index == 0
                    ? const [AutofillHints.oneTimeCode]
                    : null,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                onChanged: (value) => _handleChanged(index, value),
                style: TextStyle(
                  color: palette.ink,
                  fontSize: 21,
                  fontWeight: FontWeight.w600,
                ),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: palette.ground,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(vertical: 15),
                  border: border(palette.lineStrong),
                  enabledBorder: border(palette.lineStrong),
                  disabledBorder: border(palette.line),
                  focusedBorder: border(palette.accent, 1.6),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
