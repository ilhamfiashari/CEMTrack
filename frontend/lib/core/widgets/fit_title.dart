import 'package:flutter/material.dart';

/// Judul header yang dipecah per kata (maks. [maxLines] baris) dan otomatis
/// dikecilkan sampai kata TERPANJANG muat di lebar yang tersedia, sehingga
/// tidak pernah patah di tengah kata ("Manajeme / n User") walau tempatnya
/// sempit (HP kecil, font sistem lebar, atau ada tombol Kembali di kiri).
class FitTitle extends StatelessWidget {
  const FitTitle(
    this.text, {
    super.key,
    required this.style,
    this.minFontSize = 14,
    this.maxLines = 2,
  });

  final String text;
  final TextStyle style;
  final double minFontSize;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    // Sertakan font dari tema (mis. Inter) - tanpa ini pengukuran memakai font
    // bawaan yang lebih sempit sehingga kata terlihat muat padahal tidak.
    final measured = DefaultTextStyle.of(context).style.merge(style);
    return LayoutBuilder(
      builder: (context, constraints) {
        final base = style.fontSize ?? 20;
        var size = base;
        if (constraints.maxWidth.isFinite) {
          final words = text.split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
          while (size > minFontSize) {
            final widest = words.fold<double>(0, (max, word) {
              final painter = TextPainter(
                text: TextSpan(
                    text: word, style: measured.copyWith(fontSize: size)),
                textDirection: direction,
                textScaler: scaler,
              )..layout();
              return painter.width > max ? painter.width : max;
            });
            if (widest <= constraints.maxWidth) break;
            size -= 1;
          }
        }
        return Text(
          text,
          maxLines: maxLines,
          overflow: TextOverflow.ellipsis,
          style: style.copyWith(fontSize: size),
        );
      },
    );
  }
}
