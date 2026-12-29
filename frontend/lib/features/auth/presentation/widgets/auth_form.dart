import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:smart_emission_tracker/imports.dart';

import '../login/google_signin_button_stub.dart'
    if (dart.library.js_interop) '../login/google_signin_button_web.dart';
import 'auth_shell.dart';

/// Parts of the forms on [AuthShell]. Flat fills, one accent, a label on every
/// field; colours come from [AppPalette]. On phones the parts stand closer, so
/// that a form leaves half of the screen to the landscape.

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

/// Whether the form lies on the sheet of a phone or tablet.
bool _onSheet(BuildContext context) =>
    MediaQuery.sizeOf(context).width < AuthShell.wideBreakpoint;

/// Space between two fields: tighter when the window is short for the form.
double authFieldGap(BuildContext context, {bool long = false}) {
  if (_onSheet(context)) {
    final height = MediaQuery.sizeOf(context).height;
    return height < 740
        ? 8
        : height < 860 || long
        ? 10
        : 14;
  }
  if (long && _isShort(context, 820)) return 6;
  return _isShort(context, long ? 980 : 820) ? 10 : 18;
}

class AuthHeading extends StatelessWidget {
  const AuthHeading({
    super.key,
    required this.title,
    required this.subtitle,
    this.brief = false,
  });

  final String title;
  final String subtitle;

  /// Leaves the subtitle out on phones: it only repeats the title.
  final bool brief;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final sheet = _onSheet(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: palette.ink,
            fontSize: sheet ? 22 : 26,
            height: 1.2,
            fontWeight: FontWeight.w700,
            letterSpacing: -.5,
          ),
        ),
        if (!sheet || !brief) ...[
          SizedBox(height: sheet ? 4 : 6),
          Text(
            subtitle.replaceAll('\n', ' '),
            style: TextStyle(
              color: palette.inkSoft,
              fontSize: sheet ? 14 : 14.5,
              height: sheet ? 1.4 : 1.5,
            ),
          ),
        ],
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
    // On a phone the label lies in the field and moves to its edge.
    final sheet = _onSheet(context);

    return Column(
      crossAxisAlignment: sheet
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        if (!sheet) ...[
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
        ],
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
          // Room for the button that follows when the keyboard is up.
          scrollPadding: const EdgeInsets.only(top: 20, bottom: 72),
          decoration: InputDecoration(
            labelText: sheet ? widget.label : null,
            labelStyle: TextStyle(color: palette.inkSoft, fontSize: 15),
            floatingLabelStyle: TextStyle(
              color: palette.inkSoft,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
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
        if (sheet && widget.labelAction != null) ...[
          const SizedBox(height: 2),
          widget.labelAction!,
        ],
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

/// Six boxes for a code from an email or an authenticator.
///
/// They are the picture of one field that lies over them, so the keyboard stays
/// up while the code is typed, and a code pasted or offered by the phone fills
/// every box at once. A digit after a full code starts a new one.
class AuthOtpInput extends StatefulWidget {
  const AuthOtpInput({
    super.key,
    required this.onChanged,
    this.length = 6,
    this.enabled = true,
    this.busy = false,
    this.autofocus = false,
    this.fieldKey,
    this.rejections = 0,
  });

  final ValueChanged<String> onChanged;

  /// Counts the codes that were turned down. Each rise empties the boxes for
  /// another try.
  final int rejections;
  final int length;
  final bool enabled;

  /// A code is being checked: typing does nothing, but the field keeps its
  /// focus and the keyboard. Disabling it here instead closes the keyboard,
  /// and phone browsers do not bring it back without a tap.
  final bool busy;
  final bool autofocus;
  final Key? fieldKey;

  @override
  State<AuthOtpInput> createState() => _AuthOtpInputState();
}

class _AuthOtpInputState extends State<AuthOtpInput> {
  final _controller = TextEditingController();
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _controller.addListener(_keepCursorAtEnd);
  }

  @override
  void didUpdateWidget(AuthOtpInput old) {
    super.didUpdateWidget(old);
    if (widget.rejections == old.rejections) return;
    _controller.clear();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focus.requestFocus();
    });
  }

  // The field is invisible, so a tap on a box would move its cursor somewhere
  // nobody can see: at the start, the delete key then removes nothing.
  void _keepCursorAtEnd() {
    final selection = _controller.selection;
    final end = _controller.text.length;
    if (!selection.isCollapsed || selection.extentOffset == end) return;
    _controller.selection = TextSelection.collapsed(offset: end);
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  TextEditingValue _format(TextEditingValue old, TextEditingValue next) {
    if (widget.busy) return old;
    var digits = next.text.replaceAll(RegExp('[^0-9]'), '');
    if (digits.length > widget.length) {
      digits = digits.length == widget.length + 1 && digits.startsWith(old.text)
          ? digits.substring(widget.length)
          : digits.substring(0, widget.length);
    }
    return TextEditingValue(
      text: digits,
      selection: TextSelection.collapsed(offset: digits.length),
    );
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 54,
    child: Stack(
      children: [
        Positioned.fill(
          child: ExcludeSemantics(
            child: ListenableBuilder(
              listenable: Listenable.merge([_controller, _focus]),
              builder: (context, _) => _boxes(context),
            ),
          ),
        ),
        Positioned.fill(
          child: TextField(
            key: widget.fieldKey,
            controller: _controller,
            focusNode: _focus,
            autofocus: widget.autofocus,
            enabled: widget.enabled,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.oneTimeCode],
            inputFormatters: [TextInputFormatter.withFunction(_format)],
            onChanged: (code) {
              if (!widget.busy) widget.onChanged(code);
            },
            // On phone browsers a tap on the button would close the keyboard
            // just before a rejected code needs it again.
            onTapOutside: (_) {},
            // Room for the button under the boxes when the keyboard is up.
            scrollPadding: const EdgeInsets.only(top: 20, bottom: 96),
            showCursor: false,
            expands: true,
            maxLines: null,
            style: const TextStyle(color: Colors.transparent, fontSize: 16),
            decoration: const InputDecoration(
              filled: false,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              disabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              contentPadding: EdgeInsets.zero,
            ),
          ),
        ),
      ],
    ),
  );

  Widget _boxes(BuildContext context) {
    final palette = AppPalette.of(context);
    final code = _controller.text;
    final next = math.min(code.length, widget.length - 1);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var index = 0; index < widget.length; index++) ...[
          if (index > 0) SizedBox(width: index == widget.length ~/ 2 ? 14 : 8),
          Expanded(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 120),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: index < code.length
                    ? palette.accentTint
                    : palette.ground,
                borderRadius: BorderRadius.circular(AppPalette.controlRadius),
                border: Border.all(
                  color: _focus.hasFocus && index == next
                      ? palette.accent
                      : widget.enabled
                      ? palette.lineStrong
                      : palette.line,
                  width: _focus.hasFocus && index == next ? 1.8 : 1,
                ),
              ),
              child: Text(
                index < code.length ? code[index] : '',
                style: TextStyle(
                  color: palette.ink,
                  fontSize: 22,
                  height: 1,
                  fontWeight: FontWeight.w700,
                  fontFeatures: AppPalette.figures,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
