import 'package:smart_emission_tracker/imports.dart';
import 'package:smart_emission_tracker/shared/presentation/widgets/language_bottom_sheet.dart';

/// Tombol ubah bahasa untuk halaman-halaman autentikasi (Splash, Login,
/// Register, Lupa Password).
///
/// Dipakai sebagai bagian dari alur layout NORMAL (bukan overlay/Positioned
/// mengambang di atas konten) - selalu ditempatkan sebaris dengan
/// [CemTrackBrand] lewat Row(mainAxisAlignment: spaceBetween) atau sejenisnya,
/// supaya ruangnya benar-benar dicadangkan oleh layout dan tidak bisa
/// menimpa teks apa pun, betapapun pendek tinggi layarnya - beda dari
/// pendekatan Positioned tetap di pojok yang risikonya tumpang tindih kalau
/// konten di baliknya ikut men-scroll.
class AuthLanguageButton extends StatelessWidget {
  const AuthLanguageButton({super.key, this.compact = false});

  /// Dipakai di layout mobile/sempit - ukuran lebih kecil supaya seimbang
  /// dengan CemTrackBrand(compact: true) di sebelahnya.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LocaleCubit, Locale>(
      builder: (context, locale) {
        final label = locale.languageCode == 'en' ? 'EN' : 'ID';

        return Material(
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
            side: const BorderSide(color: Color(0xFFDDE9E3)),
          ),
          elevation: 0,
          child: InkWell(
            borderRadius: BorderRadius.circular(999),
            onTap: () => LanguageBottomSheet.show(context),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: compact ? 10 : 14,
                vertical: compact ? 6 : 8,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.language_rounded,
                    size: compact ? 16 : 18,
                    color: const Color(0xFF17325F),
                  ),
                  SizedBox(width: compact ? 4 : 6),
                  Text(
                    label,
                    style: TextStyle(
                      color: const Color(0xFF17325F),
                      fontSize: compact ? 12 : 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
