import 'package:flutter/material.dart';

/// Satu-satunya definisi merek CEMTrack: emblem, tulisan, dan warnanya.
///
/// Dipakai splash, halaman login, sidebar, dialog, dan PDF. Splash HTML
/// (`web/index.html`) dan email (`backend/resources/views/partials/brand`)
/// tidak bisa memakai widget ini, jadi angkanya disamakan di sana; kalau salah
/// satu berubah, ubah ketiganya. `test/core/widgets/cemtrack_brand_test.dart`
/// menjaga ketiganya tetap sama.
abstract final class CemTrackColors {
  static const greenDay = Color(0xFF148A2E);
  static const greenNight = Color(0xFF5FDC86);
  static const inkDay = Color(0xFF0B2347);
  static const inkNight = Color(0xFFF2F7FF);

  static Color green(Brightness b) =>
      b == Brightness.dark ? greenNight : greenDay;
  static Color ink(Brightness b) => b == Brightness.dark ? inkNight : inkDay;
}

/// Emblem lensa kaca: tubuh terang, kilau di kiri atas, tepi biru kehijauan,
/// lalu bayangan kontak dan bayangan jatuh. Semua ukuran mengikuti [size],
/// jadi emblem 40 px di sidebar adalah bentuk yang sama dengan 148 px di
/// splash.
class CemTrackEmblem extends StatelessWidget {
  const CemTrackEmblem({super.key, required this.size, this.shadow = true});

  final double size;

  /// Dimatikan di tempat yang tidak punya ruang untuk bayangan jatuh.
  final bool shadow;

  static const splashSize = 148.0;

  /// Satu tekstur untuk semua ukuran, dimuat sebelum halaman pertama tampil.
  static const ImageProvider image = ResizeImage(
    AssetImage('assets/images/new_logo_safe.png'),
    width: 384,
  );

  @override
  Widget build(BuildContext context) {
    final unit = size / splashSize;
    return SizedBox.square(
      dimension: size,
      child: DecoratedBox(
        key: const ValueKey('cemtrack-emblem'),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const RadialGradient(
            center: Alignment(0, -.08),
            radius: .56,
            colors: [
              Color(0xFFFDFEFF),
              Color(0xFFFDFEFF),
              Color(0xFFDCECF5),
              Color(0xFFA9D3E4),
            ],
            stops: [0, .60, .88, 1],
          ),
          boxShadow: shadow
              ? [
                  BoxShadow(
                    color: const Color(0x33092848),
                    blurRadius: 8 * unit,
                    offset: Offset(0, 3 * unit),
                  ),
                  BoxShadow(
                    color: const Color(0x6B092848),
                    blurRadius: 40 * unit,
                    spreadRadius: -8 * unit,
                    offset: Offset(0, 24 * unit),
                  ),
                ]
              : null,
        ),
        child: DecoratedBox(
          // Cahaya yang memantul dari dalam sisi bawah kaca.
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0x002B8CA0), Color(0x002B8CA0), Color(0x382B8CA0)],
              stops: [0, .74, 1],
            ),
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const RadialGradient(
                center: Alignment(-.32, -.56),
                radius: .44,
                colors: [Colors.white, Color(0x00FFFFFF)],
                stops: [.27, 1],
              ),
              border: Border.all(
                color: const Color(0xE6FFFFFF),
                width: (unit * 1.0).clamp(.6, 1.5),
              ),
            ),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                17 * unit,
                18 * unit,
                17 * unit,
                17 * unit,
              ),
              child: const Image(
                image: image,
                key: ValueKey('cemtrack-emblem-image'),
                filterQuality: FilterQuality.medium,
                gaplessPlayback: true,
                excludeFromSemantics: true,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Tulisan "CEMTrack": CEM hijau, Track mengikuti warna tinta tema.
class CemTrackWordmark extends StatelessWidget {
  const CemTrackWordmark({
    super.key,
    required this.fontSize,
    this.brightness,
    this.shadows,
  });

  final double fontSize;

  /// Default: kecerahan tema. Splash memakai siang/malam pemandangannya.
  final Brightness? brightness;
  final List<Shadow>? shadows;

  static const weight = FontWeight.w800;

  /// Kerapatan huruf sebanding dengan ukurannya (−1,2 px pada 40 px).
  static const tracking = -.03;

  @override
  Widget build(BuildContext context) {
    final b = brightness ?? Theme.of(context).brightness;
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: 'CEM',
            style: TextStyle(color: CemTrackColors.green(b)),
          ),
          const TextSpan(text: 'Track'),
        ],
      ),
      maxLines: 1,
      softWrap: false,
      semanticsLabel: 'CEMTrack',
      style: TextStyle(
        color: CemTrackColors.ink(b),
        fontSize: fontSize,
        height: 1,
        fontWeight: weight,
        letterSpacing: fontSize * tracking,
        shadows: shadows,
      ),
    );
  }
}

/// Emblem dan tulisan berdampingan, dengan satu baris keterangan di bawahnya.
class CemTrackBrand extends StatelessWidget {
  const CemTrackBrand({
    super.key,
    this.compact = false,
    this.caption = 'Carbon Emission Track',
  });

  final bool compact;
  final String caption;

  @override
  Widget build(BuildContext context) {
    final ink = CemTrackColors.ink(Theme.of(context).brightness);
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CemTrackEmblem(size: compact ? 44 : 58),
          SizedBox(width: compact ? 9 : 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              CemTrackWordmark(fontSize: compact ? 20 : 25),
              SizedBox(height: compact ? 4 : 6),
              Text(
                caption,
                style: TextStyle(
                  color: ink,
                  fontSize: compact ? 10.5 : 12,
                  height: 1.1,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
