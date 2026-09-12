import '../../imports.dart';

/// Menampilkan logo CEMTrack ([imageLogo]).
///
/// Asetnya punya area transparan, sedangkan warna logonya sendiri gelap.
/// Widget memberi safe-area tambahan—terutama di sisi bawah—supaya wordmark
/// dan garis dekoratif tidak pernah menempel atau terpotong oleh batas widget.
/// Pada mode gelap, backdrop putih juga ditambahkan agar logo tetap terbaca.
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
    final resolvedFit = fit == BoxFit.cover ? BoxFit.contain : fit;
    const safePadding = EdgeInsets.fromLTRB(2, 2, 2, 4);

    if (!ThemeCubit.isDarkActive) {
      return SizedBox(
        key: const ValueKey('app-logo-safe-area'),
        width: width,
        height: height,
        child: Padding(
          padding: safePadding,
          child: Image.asset(
            imageLogo,
            key: const ValueKey('app-logo-image'),
            fit: resolvedFit,
            filterQuality: filterQuality,
            cacheWidth: cacheWidth,
          ),
        ),
      );
    }

    return Container(
      key: const ValueKey('app-logo-safe-area'),
      width: width,
      height: height,
      padding: padding.add(safePadding),
      decoration: BoxDecoration(
        color: colorWhite,
        borderRadius: BorderRadius.circular(10),
      ),
      // Tanpa width/height eksplisit di sini - ukurannya mengikuti sisa
      // ruang Container setelah dikurangi padding, biar tidak overflow.
      child: Image.asset(
        imageLogo,
        key: const ValueKey('app-logo-image'),
        fit: resolvedFit,
        filterQuality: filterQuality,
        cacheWidth: cacheWidth,
      ),
    );
  }
}
