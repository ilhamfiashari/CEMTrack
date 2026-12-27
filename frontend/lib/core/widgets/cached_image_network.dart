import '../../imports.dart';

class WidgetNetworkImage extends StatelessWidget {
  final String? imageUrl;
  final double? width;
  final double? height;
  final Map<String, dynamic>? headers;
  final BoxFit fit;

  const WidgetNetworkImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.headers,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    final resolvedUrl = NetworkConsts.resolveStorageUrl(imageUrl);

    // Tidak ada foto valid - langsung tampilkan logo tanpa mencoba fetch
    // network sama sekali (sebelumnya path null/kosong tetap dikirim ke
    // CachedNetworkImage, jadi error network yang seharusnya tidak perlu
    // terjadi sama sekali untuk kasus "memang belum ada foto").
    if (resolvedUrl == null) {
      return _PhotoPlaceholder(width: width, height: height);
    }

    return CachedNetworkImage(
      imageUrl: resolvedUrl,
      width: width,
      height: height,
      fit: fit,
      errorListener: (value) {
        debugPrint('ERROR LOADING IMAGE: $value');
      },
      errorWidget: (context, url, error) =>
          _PhotoPlaceholder(width: width, height: height),
      placeholder: (context, url) => Skeletonizer(
        enabled: true,
        child: _PhotoPlaceholder(width: width, height: height),
      ),
    );
  }
}

/// Pengganti foto yang belum ada atau gagal dimuat: emblem di tengah bidang.
class _PhotoPlaceholder extends StatelessWidget {
  const _PhotoPlaceholder({this.width, this.height});

  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    color: AppPalette.of(context).sunken,
    alignment: Alignment.center,
    child: LayoutBuilder(
      builder: (context, box) {
        final side = box.biggest.shortestSide;
        return CemTrackEmblem(
          size: side.isFinite ? (side * .72).clamp(0, 96) : 64,
          shadow: false,
        );
      },
    ),
  );
}
