import 'package:flutter/services.dart';
import 'package:smart_emission_tracker/core/utils/image_file_validator.dart';
import 'package:smart_emission_tracker/features/auth/data/models/user_model.dart';
import 'package:smart_emission_tracker/imports.dart';

typedef ProfileFormData = ({
  String name,
  XFile? photo,
  String? phone,
  String? dateOfBirth,
  String? gender,
  String? address,
});

/// Formulir "Edit Profil", sama untuk User dan Admin; penyimpanannya milik
/// pemanggil.
class ProfileForm extends StatefulWidget {
  const ProfileForm({
    super.key,
    required this.user,
    required this.photoUrl,
    required this.isLoading,
    required this.onSubmit,
  });

  final UserModel user;

  /// Dari state, bukan dari [user]: foto yang baru tersimpan langsung tampil.
  final String? photoUrl;
  final bool isLoading;
  final ValueChanged<ProfileFormData> onSubmit;

  @override
  State<ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends State<ProfileForm> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.user.name);
  late final _phone = TextEditingController(text: widget.user.phone ?? '');
  late final _address = TextEditingController(text: widget.user.address ?? '');
  late DateTime? _dateOfBirth = widget.user.dateOfBirth;
  late String? _gender = widget.user.gender;
  XFile? _photo;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _address.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final image = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (image == null) return;
    // Ukuran, ekstensi, dan isi byte-nya; nama file saja bisa dipalsukan.
    final error = await ImageFileValidator.validate(image);
    if (!mounted) return;
    if (error != null) {
      CommonUtils.showSnackbar(
        context: context,
        content: error,
        bgColor: colorDanger,
      );
      return;
    }
    setState(() => _photo = image);
  }

  Future<void> _pickDateOfBirth() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dateOfBirth ?? DateTime(now.year - 20),
      firstDate: DateTime(now.year - 100),
      lastDate: now,
    );
    if (picked != null) setState(() => _dateOfBirth = picked);
  }

  String? _checkName(AppLocalizations l10n, String? value) {
    final length = value?.trim().length ?? 0;
    if (length == 0) return l10n.validatorRequiredField(l10n.profileFullName);
    if (length < 2) return l10n.profileNameMinLength;
    if (length > 50) return l10n.profileNameMaxLength;
    return null;
  }

  String? _checkPhone(AppLocalizations l10n, String? value) {
    final length = value?.trim().length ?? 0;
    return length > 0 && (length < 8 || length > 15)
        ? l10n.profilePhoneDigitsError
        : null;
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    String? filled(TextEditingController field) =>
        field.text.trim().isEmpty ? null : field.text.trim();
    widget.onSubmit((
      name: _name.text,
      photo: _photo,
      phone: filled(_phone),
      dateOfBirth: _dateOfBirth == null
          ? null
          : DateFormat('yyyy-MM-dd').format(_dateOfBirth!),
      gender: _gender,
      address: filled(_address),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final p = AppPalette.of(context);
    final input = TextStyle(color: p.ink, fontSize: 14);
    final photo = _photo;
    const size = 72.0;

    final fields = [
      Row(
        children: [
          ClipOval(
            child: photo == null
                ? AppThumbnail(
                    imageUrl: widget.photoUrl,
                    name: widget.user.name,
                    size: size,
                  )
                // Di web, path XFile adalah URL blob yang tidak bisa dibaca
                // dart:io.
                : kIsWeb
                ? Image.network(
                    photo.path,
                    width: size,
                    height: size,
                    fit: BoxFit.cover,
                  )
                : Image.file(
                    File(photo.path),
                    width: size,
                    height: size,
                    fit: BoxFit.cover,
                  ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                OutlinedButton(
                  onPressed: _pickPhoto,
                  child: Text(l10n.profileChangePhoto),
                ),
                const SizedBox(height: 6),
                Text(
                  l10n.profilePhotoHint,
                  style: TextStyle(color: p.inkFaint, fontSize: 12.5),
                ),
              ],
            ),
          ),
        ],
      ),
      AppField(
        label: l10n.profileFullName,
        child: TextFormField(
          key: const ValueKey('profile-name'),
          controller: _name,
          style: input,
          autofillHints: const [AutofillHints.name],
          decoration: appInputDecoration(context),
          validator: (value) => _checkName(l10n, value),
        ),
      ),
      AppField(
        label: l10n.profilePhoneNumber,
        child: TextFormField(
          controller: _phone,
          style: input,
          keyboardType: TextInputType.phone,
          autofillHints: const [AutofillHints.telephoneNumber],
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(15),
          ],
          decoration: appInputDecoration(context, hint: l10n.profilePhoneHint),
          validator: (value) => _checkPhone(l10n, value),
        ),
      ),
      AppField(
        label: l10n.profileDateOfBirth,
        child: InkWell(
          onTap: _pickDateOfBirth,
          borderRadius: BorderRadius.circular(AppPalette.controlRadius),
          child: InputDecorator(
            decoration: appInputDecoration(
              context,
              suffixIcon: Icon(
                Icons.calendar_today_outlined,
                size: 16,
                color: p.inkSoft,
              ),
            ),
            child: Text(
              _dateOfBirth == null
                  ? l10n.profileSelectDateOfBirth
                  : DateFormat('d MMMM yyyy').format(_dateOfBirth!),
              overflow: TextOverflow.ellipsis,
              style: input.copyWith(
                color: _dateOfBirth == null ? p.inkFaint : p.ink,
              ),
            ),
          ),
        ),
      ),
      AppField(
        label: l10n.profileGender,
        child: Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            // Nilainya tetap Bahasa Indonesia karena dikirim apa adanya ke
            // backend; hanya labelnya yang diterjemahkan.
            for (final (value, label) in [
              ('Laki-laki', l10n.profileGenderMale),
              ('Perempuan', l10n.profileGenderFemale),
            ])
              ChoiceChip(
                label: Text(label),
                selected: _gender == value,
                onSelected: (_) => setState(() => _gender = value),
              ),
          ],
        ),
      ),
      AppField(
        label: l10n.profileAddress,
        child: TextFormField(
          controller: _address,
          style: input,
          minLines: 1,
          maxLines: 3,
          decoration: appInputDecoration(
            context,
            hint: l10n.profileAddressHint,
          ),
          validator: (value) => (value?.trim().length ?? 0) > 200
              ? l10n.profileAddressMaxLength
              : null,
        ),
      ),
    ];

    return Form(
      key: _formKey,
      child: AppDialogFrame(
        title: l10n.profileEditProfileButton,
        padding: const EdgeInsets.fromLTRB(24, 10, 24, 24),
        actions: [
          OutlinedButton(
            onPressed: () => context.pop(),
            child: Text(l10n.profileCancelButton),
          ),
          AppSubmitButton(
            label: l10n.profileSaveButton,
            isLoading: widget.isLoading,
            onPressed: _submit,
          ),
        ],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, field) in fields.indexed) ...[
              if (i > 0) const SizedBox(height: 20),
              field,
            ],
          ],
        ),
      ),
    );
  }
}
