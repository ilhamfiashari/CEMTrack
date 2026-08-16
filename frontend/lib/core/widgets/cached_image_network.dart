import '../../imports.dart';

class WidgetNetworkImage extends StatelessWidget {
  final String? imageUrl;
  final double? width;
  final double? height;
  final Map<String, dynamic>? headers;

  const WidgetNetworkImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.headers,
  });

  @override
  Widget build(BuildContext context) {
    final resolvedUrl = NetworkConsts.resolveStorageUrl(imageUrl);

    // Tidak ada foto valid - langsung tampilkan logo tanpa mencoba fetch
    // network sama sekali (sebelumnya path null/kosong tetap dikirim ke
    // CachedNetworkImage, jadi error network yang seharusnya tidak perlu
    // terjadi sama sekali untuk kasus "memang belum ada foto").
    if (resolvedUrl == null) {
      return Image.asset(imageLogo,
          width: width, height: height, fit: BoxFit.cover);
    }

    return CachedNetworkImage(
      imageUrl: resolvedUrl,
      width: width,
      height: height,
      fit: BoxFit.cover,
      errorListener: (value) {
        debugPrint('ERROR LOADING IMAGE: $value');
      },
      errorWidget: (context, url, error) => Image.asset(imageLogo,
          width: width, height: height, fit: BoxFit.cover),
      placeholder: (context, url) => Skeletonizer(
        enabled: true,
        child: Image.asset(imageLogo,
            width: width, height: height, fit: BoxFit.cover),
      ),
    );
  }
}
