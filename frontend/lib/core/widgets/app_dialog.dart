import '../../imports.dart';

/// Head, body and foot of a dialog or of a page that holds one form.
///
/// The head and the foot stay in place; the body scrolls between them.
class AppDialogFrame extends StatelessWidget {
  const AppDialogFrame({
    super.key,
    required this.title,
    this.subtitle,
    this.actions = const [],
    this.scrollable = true,
    this.padding = const EdgeInsets.fromLTRB(24, 4, 24, 24),
    this.onClose,
    this.closable = true,
    required this.child,
  });

  final String title;
  final String? subtitle;

  /// Buttons of the foot, the main one last.
  final List<Widget> actions;

  /// False for a body that scrolls by itself.
  final bool scrollable;
  final EdgeInsetsGeometry padding;

  /// Closes the route when null.
  final VoidCallback? onClose;

  /// False when one of the [actions] has to be chosen.
  final bool closable;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 12, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          color: p.ink,
                          fontSize: 18,
                          height: 1.3,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -.2,
                        ),
                      ),
                      if (subtitle != null)
                        Text(
                          subtitle!,
                          style: TextStyle(
                            color: p.inkSoft,
                            fontSize: 13.5,
                            height: 1.45,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              if (closable)
                IconButton(
                  onPressed: onClose ?? () => Navigator.of(context).pop(),
                  tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                  icon: Icon(Icons.close_rounded, size: 20, color: p.inkSoft),
                ),
            ],
          ),
        ),
        Flexible(
          child: scrollable
              ? SingleChildScrollView(padding: padding, child: child)
              : Padding(padding: padding, child: child),
        ),
        if (actions.isNotEmpty) ...[
          const Divider(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                for (final (i, action) in actions.indexed) ...[
                  if (i > 0) const SizedBox(width: 10),
                  Flexible(child: action),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// [AppDialogFrame] in a dialog of limited width, and never taller than the
/// screen.
class AppDialog extends StatelessWidget {
  const AppDialog({
    super.key,
    required this.title,
    this.subtitle,
    this.actions = const [],
    this.maxWidth = 480,
    this.scrollable = true,
    this.closable = true,
    this.padding = const EdgeInsets.fromLTRB(24, 4, 24, 24),
    required this.child,
  });

  final String title;
  final String? subtitle;
  final List<Widget> actions;
  final double maxWidth;
  final bool scrollable;
  final bool closable;
  final EdgeInsetsGeometry padding;
  final Widget child;

  @override
  Widget build(BuildContext context) => AppDialogSurface(
    maxWidth: maxWidth,
    child: AppDialogFrame(
      title: title,
      subtitle: subtitle,
      actions: actions,
      scrollable: scrollable,
      closable: closable,
      padding: padding,
      child: child,
    ),
  );
}

/// The bare dialog, for a child that brings its own [AppDialogFrame].
class AppDialogSurface extends StatelessWidget {
  const AppDialogSurface({super.key, this.maxWidth = 480, required this.child});

  final double maxWidth;
  final Widget child;

  @override
  Widget build(BuildContext context) => Dialog(
    clipBehavior: Clip.antiAlias,
    insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth, maxHeight: 760),
      child: child,
    ),
  );
}

/// Label above a control, with an optional note under it.
class AppField extends StatelessWidget {
  const AppField({
    super.key,
    required this.label,
    this.note,
    required this.child,
  });

  final String label;
  final String? note;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: p.ink,
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 7),
        child,
        if (note != null) ...[
          const SizedBox(height: 5),
          Text(note!, style: TextStyle(color: p.inkFaint, fontSize: 12.5)),
        ],
      ],
    );
  }
}

/// Labelled text field of a form.
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.note,
    this.maxLength,
    this.lines = 1,
    this.keyboardType,
    this.validator,
  });

  final String label;
  final TextEditingController controller;
  final String? hint;
  final String? note;
  final int? maxLength;

  /// Lines shown at least; a longer text makes the field grow a little.
  final int lines;
  final TextInputType? keyboardType;
  final FormFieldValidator<String>? validator;

  @override
  Widget build(BuildContext context) => AppField(
    label: label,
    note: note,
    child: TextFormField(
      controller: controller,
      maxLength: maxLength,
      minLines: lines,
      maxLines: lines == 1 ? 1 : lines * 2,
      keyboardType: keyboardType,
      style: TextStyle(color: AppPalette.of(context).ink, fontSize: 14),
      decoration: appInputDecoration(
        context,
        hint: hint,
      ).copyWith(hintMaxLines: lines),
      validator: validator,
    ),
  );
}

/// Look of every text field in a form.
InputDecoration appInputDecoration(
  BuildContext context, {
  String? hint,
  String? suffixText,
  Widget? suffixIcon,
}) {
  final p = AppPalette.of(context);
  OutlineInputBorder border(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(AppPalette.controlRadius),
    borderSide: BorderSide(color: color),
  );
  return InputDecoration(
    isDense: true,
    hintText: hint,
    hintStyle: TextStyle(color: p.inkFaint, fontSize: 14),
    suffixText: suffixText,
    suffixIcon: suffixIcon,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
    enabledBorder: border(p.lineStrong),
    focusedBorder: border(p.accent),
    errorBorder: border(p.danger),
    focusedErrorBorder: border(p.danger),
    errorMaxLines: 3,
  );
}

/// Choice from a list, as a field of a form.
class AppSelectField<T> extends StatelessWidget {
  const AppSelectField({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
    this.hint,
    this.validator,
  });

  final Map<T, String> options;
  final T? selected;
  final ValueChanged<T?> onChanged;
  final String? hint;
  final FormFieldValidator<T>? validator;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    return DropdownButtonFormField<T>(
      // The key follows the value: it may be set from outside.
      key: ValueKey(selected),
      initialValue: selected,
      isExpanded: true,
      icon: Icon(Icons.expand_more_rounded, size: 18, color: p.inkSoft),
      dropdownColor: p.surface,
      borderRadius: BorderRadius.circular(AppPalette.controlRadius),
      style: TextStyle(fontFamily: kAppFontFamily, color: p.ink, fontSize: 14),
      hint: hint == null
          ? null
          : Text(
              hint!,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: p.inkFaint, fontSize: 14),
            ),
      decoration: appInputDecoration(context),
      validator: validator,
      items: [
        for (final entry in options.entries)
          DropdownMenuItem(
            value: entry.key,
            child: Text(entry.value, overflow: TextOverflow.ellipsis),
          ),
      ],
      onChanged: onChanged,
    );
  }
}

/// Photo of a form: an upload box while there is none, then the photo and how
/// to change it.
class AppPhotoPicker extends StatelessWidget {
  const AppPhotoPicker({
    super.key,
    required this.selectedImage,
    this.existingUrl,
    required this.emptyTitle,
    required this.emptyHint,
    required this.selectedTitle,
    required this.selectedHint,
    required this.onPick,
    required this.onClear,
  });

  final XFile? selectedImage;
  final String? existingUrl;
  final String emptyTitle;
  final String emptyHint;
  final String selectedTitle;
  final String selectedHint;
  final VoidCallback onPick;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final p = AppPalette.of(context);
    final image = selectedImage;
    final hasPhoto = image != null || existingUrl != null;
    return Material(
      color: hasPhoto ? p.surface : p.sunken,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppPalette.controlRadius),
        side: BorderSide(color: p.lineStrong),
      ),
      child: InkWell(
        onTap: onPick,
        child: SizedBox(
          height: 96,
          child: Row(
            children: [
              SizedBox(
                width: 116,
                height: 96,
                child: image != null
                    // Di web, path XFile adalah URL blob yang tidak bisa
                    // dibaca dart:io.
                    ? kIsWeb
                          ? Image.network(image.path, fit: BoxFit.cover)
                          : Image.file(File(image.path), fit: BoxFit.cover)
                    : existingUrl != null
                    ? WidgetNetworkImage(
                        imageUrl: existingUrl,
                        width: 116,
                        height: 96,
                      )
                    : Icon(
                        Icons.add_photo_alternate_outlined,
                        size: 28,
                        color: p.inkSoft,
                      ),
              ),
              if (hasPhoto) const SizedBox(width: 14),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hasPhoto ? selectedTitle : emptyTitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: p.ink,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      hasPhoto ? selectedHint : emptyHint,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: p.inkSoft, fontSize: 13),
                    ),
                  ],
                ),
              ),
              if (image != null)
                IconButton(
                  onPressed: onClear,
                  tooltip: MaterialLocalizations.of(
                    context,
                  ).deleteButtonTooltip,
                  icon: Icon(Icons.close_rounded, size: 18, color: p.inkSoft),
                ),
              const SizedBox(width: 6),
            ],
          ),
        ),
      ),
    );
  }
}

/// Primary button that shows its work.
class AppSubmitButton extends StatelessWidget {
  const AppSubmitButton({
    super.key,
    required this.label,
    required this.isLoading,
    required this.onPressed,
  });

  final String label;
  final bool isLoading;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => FilledButton(
    onPressed: isLoading ? null : onPressed,
    child: isLoading
        ? const SizedBox.square(
            dimension: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : Text(label),
  );
}
