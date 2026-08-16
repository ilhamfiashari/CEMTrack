import '../../imports.dart';

/// Menampilkan logo CEMTrack ([imageLogo]).
///
/// Asetnya punya area transparan, sedangkan warna logonya sendiri gelap
/// (hijau tua/navy) - jadi kalau ditaruh langsung di atas background gelap
/// (mode gelap), logo jadi nyaris tidak kelihatan. Widget ini otomatis
/// menambahkan backdrop putih persegi (rounded) di belakang logo khusus saat
/// mode gelap aktif, sementara tampilan mode terang dibiarkan seperti semula.
///
/// Backdropnya sengaja persegi, bukan lingkaran - logo asli berbentuk
/// potret (ikon + wordmark "CEMTrack" di bawahnya) yang menyentuh sudut
/// gambar, jadi backdrop lingkaran akan memotong sebagian logo.
class AppLogo extends StatelessWidget {
  final double? width;
  final double? height;
  final BoxFit fit;
  final FilterQuality filterQuality;
  final int? cacheWidth;
  final EdgeInsetsGeometry padding;

  const AppLogo({
    super.key,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.filterQuality = FilterQuality.high,
    this.cacheWidth,
    this.padding = const EdgeInsets.all(6),
  });

  @override
  Widget build(BuildContext context) {
    if (!ThemeCubit.isDarkActive) {
      return Image.asset(
        imageLogo,
        width: width,
        height: height,
        fit: fit,
        filterQuality: filterQuality,
        cacheWidth: cacheWidth,
      );
    }

    return Container(
      width: width,
      height: height,
      padding: padding,
      decoration: BoxDecoration(
        color: colorWhite,
        borderRadius: BorderRadius.circular(10),
      ),
      // Tanpa width/height eksplisit di sini - ukurannya mengikuti sisa
      // ruang Container setelah dikurangi padding, biar tidak overflow.
      child: Image.asset(
        imageLogo,
        fit: fit,
        filterQuality: filterQuality,
      ),
    );
  }
}
