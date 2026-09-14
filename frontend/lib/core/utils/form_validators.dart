import 'package:smart_emission_tracker/l10n/generated/app_localizations.dart';

/// Validator form yang dipakai bersama oleh semua form input admin (About,
/// FAQ, Insight Pengukuran Emisi, Tips Ramah Lingkungan, Kebijakan Privasi)
/// - sebelumnya tiap form punya validasi sendiri-sendiri yang cuma mengecek
/// `value.isEmpty` (lolos kalau isinya spasi doang) dan beberapa field
/// (mis. "Urutan" di Tips Ramah Lingkungan) tidak divalidasi sama sekali.
class FormValidators {
  FormValidators._();

  /// Wajib diisi, TIDAK lolos kalau isinya cuma spasi (beda dari
  /// `value.isEmpty` polos yang sebelumnya dipakai di semua form ini).
  static String? required(
    AppLocalizations l10n,
    String? value, {
    String? label,
  }) {
    if (value == null || value.trim().isEmpty) {
      return l10n.validatorRequiredField(label ?? l10n.validatorThisField);
    }
    return null;
  }

  /// Wajib diisi DAN minimal [minLength] karakter (setelah di-trim) -
  /// dipakai untuk field seperti judul/deskripsi yang isi sepatah-dua-patah
  /// kata jelas belum masuk akal jadi konten.
  static String? Function(String?) requiredMinLength(
    AppLocalizations l10n,
    int minLength, {
    String? label,
  }) {
    return (value) {
      final resolvedLabel = label ?? l10n.validatorThisField;
      final trimmed = value?.trim() ?? '';
      if (trimmed.isEmpty) return l10n.validatorRequiredField(resolvedLabel);
      if (trimmed.length < minLength) {
        return l10n.validatorMinLength(resolvedLabel, minLength);
      }
      return null;
    };
  }

  /// Wajib diisi angka bulat >= [min] - dipakai untuk field numerik yang
  /// sebelumnya diam-diam jadi 0 kalau diisi teks bukan angka (mis. field
  /// "Urutan" Tips Ramah Lingkungan).
  static String? requiredInteger(
    AppLocalizations l10n,
    String? value, {
    String? label,
    int min = 0,
  }) {
    final resolvedLabel = label ?? l10n.validatorThisField;
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return l10n.validatorRequiredField(resolvedLabel);
    final parsed = int.tryParse(trimmed);
    if (parsed == null) return l10n.validatorMustBeNumber(resolvedLabel);
    if (parsed < min) return l10n.validatorMinValue(resolvedLabel, min);
    return null;
  }

  /// Format versi sederhana "x.y" atau "x.y.z" (angka dipisah titik) -
  /// dipakai untuk field "Versi Aplikasi" di Tentang Aplikasi, yang
  /// sebelumnya menerima teks bebas apa saja asal tidak kosong.
  static final _versionPattern = RegExp(r'^\d+(\.\d+){1,2}$');
  static String? version(
    AppLocalizations l10n,
    String? value, {
    String? label,
  }) {
    final resolvedLabel = label ?? l10n.validatorVersionLabel;
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return l10n.validatorRequiredField(resolvedLabel);
    if (!_versionPattern.hasMatch(trimmed)) {
      return l10n.validatorVersionFormat(resolvedLabel);
    }
    return null;
  }
}
