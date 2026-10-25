import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

/// Lapisan atmosfer untuk latar halaman autentikasi: awan yang melayang,
/// daun yang jatuh, dan embusan angin yang menggerakkan keduanya.
///
/// Murni digambar dengan [CustomPainter] dan satu [Ticker] (tanpa aset atau
/// paket tambahan). Semua posisi dihitung dari waktu simulasi sehingga tidak
/// ada objek yang dialokasikan per frame selain shader daun. Tidak menangkap
/// sentuhan, disembunyikan dari semantics, dan berhenti bergerak saat sistem
/// meminta animasi dikurangi.
class SkyAmbience extends StatefulWidget {
  const SkyAmbience({super.key, required this.isDark});

  final bool isDark;

  @override
  State<SkyAmbience> createState() => _SkyAmbienceState();
}

class _SkyAmbienceState extends State<SkyAmbience>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  final _SkyClock _clock = _SkyClock();
  late _SkyPainter _painter;
  Duration _last = Duration.zero;

  @override
  void initState() {
    super.initState();
    _painter = _SkyPainter(clock: _clock, isDark: widget.isDark);
    _ticker = createTicker(_onTick);
  }

  void _onTick(Duration elapsed) {
    // Dibatasi supaya tab yang lama di latar belakang tidak membuat daun
    // "melompat" saat kembali ke foreground.
    final dt = ((elapsed - _last).inMicroseconds / 1e6).clamp(0.0, 0.05);
    _last = elapsed;
    _clock.advance(dt);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (reduceMotion) {
      if (_ticker.isActive) _ticker.stop();
      _clock.advance(0);
    } else if (!_ticker.isActive) {
      _last = Duration.zero;
      _ticker.start();
    }
  }

  @override
  void didUpdateWidget(SkyAmbience oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isDark != widget.isDark) {
      _painter = _SkyPainter(clock: _clock, isDark: widget.isDark);
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: IgnorePointer(
        child: RepaintBoundary(
          child: CustomPaint(painter: _painter, size: Size.infinite),
        ),
      ),
    );
  }
}

/// Waktu simulasi + angin. [windX] adalah jarak total yang sudah "ditiup"
/// angin (px), diakumulasi supaya embusan mempercepat benda tanpa lompatan.
class _SkyClock extends ChangeNotifier {
  // Mulai dari nilai tidak nol agar frame pertama (dan mode kurangi animasi)
  // sudah terlihat berisi, bukan semua awan/daun di titik awal.
  double t = 12;
  double windX = 0;
  double gust = 0;

  /// Akumulasi gust: daun terangkat (jatuh lebih lambat) dan berputar lebih
  /// cepat selama embusan, lalu kembali jatuh saat angin reda.
  double lift = 0;
  double spin = 0;

  void advance(double dt) {
    t += dt;
    // Embusan datang bergelombang ~ tiap 20 detik, dengan "napas" yang
    // lebih kecil di antaranya supaya angin tidak pernah benar-benar mati.
    final pulse = math.max(0.0, math.sin(t * 0.31 + 1.0));
    final breath = 0.10 + 0.08 * math.sin(t * 0.8);
    gust = math.min(
      1.0,
      math.pow(pulse, 1.4) * (0.78 + 0.22 * math.sin(t * 0.11)) +
          breath * (1 - pulse),
    );
    final velocity = 16 + gust * 190 + 8 * math.sin(t * 0.9);
    windX += velocity * dt;
    lift += gust * dt * 38;
    spin += gust * dt * 2.4;
    notifyListeners();
  }
}

class _Puff {
  const _Puff(this.along, this.lift, this.radius);

  /// Posisi sepanjang awan, 0..1.
  final double along;

  /// Penyimpangan vertikal kecil agar tepi awan tidak simetris.
  final double lift;

  /// Pengali jari-jari.
  final double radius;
}

class _Cloud {
  const _Cloud({
    required this.x0,
    required this.yFrac,
    required this.wFrac,
    required this.hRatio,
    required this.speed,
    required this.opacity,
    required this.phase,
    required this.puffs,
  });

  final double x0;
  final double yFrac;
  final double wFrac;
  final double hRatio;
  final double speed;
  final double opacity;
  final double phase;
  final List<_Puff> puffs;
}

class _Leaf {
  const _Leaf({
    required this.baseX,
    required this.y0,
    required this.size,
    required this.fall,
    required this.swayAmp,
    required this.swayFreq,
    required this.swayPhase,
    required this.tumbleFreq,
    required this.tumblePhase,
    required this.rot0,
    required this.windK,
    required this.colorIndex,
    required this.foreground,
    required this.alpha,
    required this.widthK,
  });

  final double baseX;
  final double y0;
  final double size;
  final double fall;
  final double swayAmp;
  final double swayFreq;
  final double swayPhase;
  final double tumbleFreq;
  final double tumblePhase;
  final double rot0;
  final double windK;
  final int colorIndex;

  /// Daun besar di depan, digambar sedikit buram seperti foto latarnya.
  final bool foreground;

  /// Daun yang jauh sedikit transparan agar terasa berlapis.
  final double alpha;

  /// Kelangsingan daun (0.6 = langsing seperti daun mangga, 1 = lebar).
  final double widthK;
}

class _Streak {
  const _Streak(
      this.yFrac, this.x0, this.len, this.speedK, this.alpha, this.slope);

  final double yFrac;
  final double x0;
  final double len;
  final double speedK;
  final double alpha;
  final double slope;
}

class _Wisp {
  const _Wisp({
    required this.yFrac,
    required this.xFrac,
    required this.lenFrac,
    required this.amp,
    required this.period,
    required this.phase,
    required this.thickness,
  });

  final double yFrac;
  final double xFrac;
  final double lenFrac;
  final double amp;
  final double period;
  final double phase;
  final double thickness;
}

class _SkyPainter extends CustomPainter {
  _SkyPainter({required this.clock, required this.isDark})
      : super(repaint: clock) {
    final rnd = math.Random(42);
    for (var i = 0; i < 6; i++) {
      final n = 7 + rnd.nextInt(3);
      clouds.add(
        _Cloud(
          x0: rnd.nextDouble(),
          yFrac: 0.03 + (i / 6) * 0.40 + rnd.nextDouble() * 0.04,
          wFrac: 0.20 + rnd.nextDouble() * 0.22,
          hRatio: 0.30 + rnd.nextDouble() * 0.10,
          speed: 5 + rnd.nextDouble() * 9,
          opacity: 0.45 + rnd.nextDouble() * 0.45,
          phase: rnd.nextDouble() * math.pi * 2,
          puffs: [
            for (var j = 0; j < n; j++)
              _Puff(
                j / (n - 1),
                (rnd.nextDouble() - .5) * .22,
                0.78 + rnd.nextDouble() * 0.40,
              ),
          ],
        ),
      );
    }
    for (var i = 0; i < 46; i++) {
      final foreground = i < 5;
      final far = !foreground && i % 3 == 0;
      leaves.add(
        _Leaf(
          baseX: rnd.nextDouble(),
          y0: rnd.nextDouble(),
          size: foreground
              ? 30 + rnd.nextDouble() * 14
              : far
                  ? 6 + rnd.nextDouble() * 5
                  : 10 + rnd.nextDouble() * 14,
          fall: foreground
              ? 20 + rnd.nextDouble() * 14
              : far
                  ? 14 + rnd.nextDouble() * 12
                  : 26 + rnd.nextDouble() * 28,
          swayAmp: 16 + rnd.nextDouble() * 50,
          swayFreq: 0.5 + rnd.nextDouble() * 0.8,
          swayPhase: rnd.nextDouble() * math.pi * 2,
          tumbleFreq: 0.8 + rnd.nextDouble() * 1.6,
          tumblePhase: rnd.nextDouble() * math.pi * 2,
          rot0: rnd.nextDouble() * math.pi * 2,
          windK: far
              ? 0.45 + rnd.nextDouble() * 0.3
              : 0.7 + rnd.nextDouble() * 0.9,
          colorIndex: rnd.nextInt(_leafColors.length),
          foreground: foreground,
          alpha: far ? 0.55 : 1.0,
          widthK: 0.62 + rnd.nextDouble() * 0.42,
        ),
      );
    }
    for (var i = 0; i < 7; i++) {
      wisps.add(
        _Wisp(
          yFrac: 0.06 + i * 0.12 + rnd.nextDouble() * 0.05,
          xFrac: rnd.nextDouble() * 0.30,
          lenFrac: 0.38 + rnd.nextDouble() * 0.28,
          amp: 16 + rnd.nextDouble() * 30,
          period: 7 + rnd.nextDouble() * 6,
          phase: rnd.nextDouble(),
          thickness: 1.6 + rnd.nextDouble() * 1.6,
        ),
      );
    }
    for (var i = 0; i < 34; i++) {
      streaks.add(
        _Streak(
          rnd.nextDouble(),
          rnd.nextDouble(),
          28 + rnd.nextDouble() * 80,
          0.7 + rnd.nextDouble() * 1.1,
          0.35 + rnd.nextDouble() * 0.5,
          (rnd.nextDouble() - .35) * 0.12,
        ),
      );
    }

    // Shader awan berjari-jari 1: dibentuk sekali lalu diskalakan lewat
    // transformasi canvas, jadi menggambar puff tidak membuat shader baru.
    ui.Shader puffShader(Color c) => ui.Gradient.radial(
          Offset.zero,
          1,
          [c, c.withValues(alpha: c.a * .82), c.withValues(alpha: 0)],
          const [0, .66, 1],
        );
    _body.shader = puffShader(
      isDark ? const Color(0x4DBCCDEB) : const Color(0xCCFFFFFF),
    );
    _shade.shader = puffShader(
      isDark ? const Color(0x59243759) : const Color(0x599DB8D8),
    );
    _highlight.shader = puffShader(
      isDark ? const Color(0x2EDCE6F7) : const Color(0x99FFFFFF),
    );
  }

  final _SkyClock clock;
  final bool isDark;

  final List<_Cloud> clouds = [];
  final List<_Leaf> leaves = [];
  final List<_Wisp> wisps = [];
  final List<_Streak> streaks = [];

  final Paint _body = Paint();
  final Paint _shade = Paint();
  final Paint _highlight = Paint();

  static const _leafColors = <(Color, Color)>[
    (Color(0xFF8FCB45), Color(0xFF4E9A32)),
    (Color(0xFF6FBF4A), Color(0xFF2F8142)),
    (Color(0xFFA8D548), Color(0xFF63A733)),
    (Color(0xFF5DB55A), Color(0xFF2A7A48)),
    (Color(0xFFD4D23A), Color(0xFF8DAE2E)),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    for (final cloud in clouds) {
      _drawCloud(canvas, size, cloud);
    }
    for (final wisp in wisps) {
      _drawWisp(canvas, size, wisp);
    }
    for (final streak in streaks) {
      _drawStreak(canvas, size, streak);
    }
    final count = size.width > 900 ? leaves.length : 26;
    for (var i = count - 1; i >= 0; i--) {
      _drawLeaf(canvas, size, leaves[i]);
    }
    canvas.restore();
  }

  void _puff(
      Canvas canvas, double cx, double cy, double rx, double ry, Paint p) {
    canvas.save();
    canvas.translate(cx, cy);
    canvas.scale(rx, ry);
    canvas.drawCircle(Offset.zero, 1, p);
    canvas.restore();
  }

  void _drawCloud(Canvas canvas, Size size, _Cloud cloud) {
    final w = (size.width * cloud.wFrac).clamp(150.0, 520.0);
    final h = w * cloud.hRatio;
    final span = size.width + w * 1.4;
    final x = ((cloud.x0 * span + clock.t * cloud.speed + clock.windX * 0.12) %
            span) -
        w * 0.7;
    final y =
        size.height * cloud.yFrac + math.sin(clock.t * 0.12 + cloud.phase) * 4;

    final tint = ColorFilter.mode(
      Color.fromRGBO(255, 255, 255, cloud.opacity),
      BlendMode.modulate,
    );
    _body.colorFilter = tint;
    _shade.colorFilter = tint;
    _highlight.colorFilter = tint;

    // Bayangan kebiruan di dasar, badan putih, lalu sorotan di puncak: tiga
    // lapis ini yang membuat awan terlihat bervolume, bukan bercak datar.
    for (final p in cloud.puffs) {
      final dome = math.sin(p.along * math.pi);
      final r = h * (0.62 + 0.55 * dome) * p.radius;
      final cx = x + p.along * w;
      final cy = y + h * 0.5 - dome * h * 0.45 + p.lift * h;
      _puff(canvas, cx, cy + r * 0.28, r * 1.25, r * 0.78, _shade);
    }
    for (final p in cloud.puffs) {
      final dome = math.sin(p.along * math.pi);
      final r = h * (0.62 + 0.55 * dome) * p.radius;
      final cx = x + p.along * w;
      final cy = y + h * 0.5 - dome * h * 0.45 + p.lift * h;
      _puff(canvas, cx, cy, r * 1.2, r * 0.82, _body);
    }
    for (final p in cloud.puffs) {
      final dome = math.sin(p.along * math.pi);
      if (dome < .25) continue;
      final r = h * (0.40 + 0.35 * dome) * p.radius;
      final cx = x + p.along * w - r * 0.18;
      final cy = y + h * 0.5 - dome * h * 0.62 + p.lift * h;
      _puff(canvas, cx, cy, r, r * 0.7, _highlight);
    }
  }

  void _drawWisp(Canvas canvas, Size size, _Wisp wisp) {
    final p = (clock.t / wisp.period + wisp.phase) % 1;
    final envelope = math.sin(p * math.pi) * (0.22 + 0.78 * clock.gust);
    if (envelope < 0.02) return;

    final len = size.width * wisp.lenFrac;
    final sx = size.width * wisp.xFrac + p * size.width * 0.35;
    final sy = size.height * wisp.yFrac;
    final path = Path()
      ..moveTo(sx, sy)
      ..cubicTo(
        sx + len * .28,
        sy - wisp.amp,
        sx + len * .55,
        sy + wisp.amp,
        sx + len * .78,
        sy - wisp.amp * .15,
      )
      ..cubicTo(
        sx + len * .90,
        sy - wisp.amp * .55,
        sx + len * 1.02,
        sy - wisp.amp * .35,
        sx + len,
        sy - wisp.amp * .05,
      );
    // Ikal di ujung: ciri khas pusaran embusan angin pada ilustrasi udara.
    final curl = wisp.amp * 0.55;
    path.arcTo(
      Rect.fromCircle(
          center: Offset(sx + len, sy - wisp.amp * .05 - curl), radius: curl),
      math.pi / 2,
      -math.pi * 1.75,
      false,
    );
    final metric = path.computeMetrics().first;
    final head = (p * 1.35).clamp(0.0, 1.0);
    final tail = (p * 1.35 - 0.45).clamp(0.0, 1.0);
    if (head - tail < 0.02) return;
    final segment = metric.extractPath(
      metric.length * tail,
      metric.length * head,
    );
    // Lapisan kebiruan tipis di bawah garis putih: tanpa ini garis putih
    // hilang di langit yang pucat.
    canvas.drawPath(
      segment,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = wisp.thickness * 3.2
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.4)
        ..color = (isDark ? const Color(0xFF6F8FC7) : const Color(0xFF8DB8E6))
            .withValues(alpha: .28 * envelope),
    );
    canvas.drawPath(
      segment,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = wisp.thickness
        ..color = (isDark ? const Color(0xFFCFE0FF) : Colors.white)
            .withValues(alpha: (isDark ? .55 : .9) * envelope),
    );
  }

  /// Goresan angin pendek yang melesat saat gust, digerakkan langsung oleh
  /// jarak tiup [windX] sehingga ikut menyentak ketika embusan datang.
  void _drawStreak(Canvas canvas, Size size, _Streak st) {
    final a = math.pow(clock.gust, 0.8).toDouble() * st.alpha;
    if (a < 0.03) return;
    final span = size.width + st.len * 2;
    final x = ((st.x0 * span + clock.windX * st.speedK * 1.6) % span) - st.len;
    final y = size.height * st.yFrac;
    final len = st.len * (0.35 + clock.gust);
    final head = Offset(x, y);
    final tail = Offset(x - len, y - len * st.slope);
    canvas.drawLine(
      tail,
      head,
      Paint()
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 1.3
        ..shader = ui.Gradient.linear(
          tail,
          head,
          [
            (isDark ? const Color(0xFFCFE0FF) : Colors.white)
                .withValues(alpha: 0),
            (isDark ? const Color(0xFFCFE0FF) : Colors.white)
                .withValues(alpha: a * .8),
          ],
        ),
    );
  }

  void _drawLeaf(Canvas canvas, Size size, _Leaf leaf) {
    final spanX = size.width + 120;
    final spanY = size.height + 120;
    final y =
        ((leaf.y0 * spanY + clock.t * leaf.fall - clock.lift * leaf.windK) %
                spanY) -
            60 +
            math.sin(clock.t * 4.1 + leaf.swayPhase) * clock.gust * 6;
    final sway =
        math.sin(clock.t * leaf.swayFreq + leaf.swayPhase) * leaf.swayAmp;
    final flutter = math.sin(clock.t * 5.3 + leaf.tumblePhase) * clock.gust * 9;
    final x = ((leaf.baseX * spanX +
                sway +
                flutter +
                clock.windX * leaf.windK * 0.9) %
            spanX) -
        60;

    // Daun terguling di udara: lebar tampak mengikuti cos(sudut guling),
    // saat melewati nol sisi belakangnya (lebih gelap) yang terlihat.
    final tumble = clock.t * leaf.tumbleFreq +
        leaf.tumblePhase +
        clock.spin * leaf.tumbleFreq;
    final flip = math.cos(tumble);
    final scaleX = math.max(0.14, flip.abs());
    final lean =
        math.sin(clock.t * leaf.swayFreq * 0.9 + leaf.swayPhase) * 0.55 +
            clock.gust * 0.95;

    final s = leaf.size;
    final (top, bottom) = _leafColors[leaf.colorIndex];
    final dim = isDark ? 0.42 : 0.0;
    final back = flip < 0 ? 0.22 : 0.0;
    Color tone(Color c) =>
        Color.lerp(c, Colors.black, math.min(0.8, dim + back))!
            .withValues(alpha: leaf.alpha);

    canvas.save();
    canvas.translate(x, y);
    canvas.rotate(leaf.rot0 + lean);
    canvas.scale(scaleX, 1);

    final path = Path()
      ..moveTo(0, -s)
      ..cubicTo(
          s * .95 * leaf.widthK, -s * .55, s * .78 * leaf.widthK, s * .55, 0, s)
      ..cubicTo(-s * .78 * leaf.widthK, s * .55, -s * .95 * leaf.widthK,
          -s * .55, 0, -s)
      ..close();
    final fill = Paint()
      ..shader = ui.Gradient.linear(
        Offset(0, -s),
        Offset(0, s),
        [tone(top), tone(bottom)],
      );
    if (leaf.foreground) {
      fill.maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.6);
    }
    canvas.drawPath(path, fill);

    if (!leaf.foreground) {
      final vein = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(0.6, s * 0.06)
        ..color = tone(bottom).withValues(alpha: .75 * leaf.alpha);
      canvas.drawLine(Offset(0, -s * .92), Offset(0, s * 1.12), vein);
      vein.strokeWidth = math.max(0.4, s * 0.035);
      for (final f in const [-.45, -.05, .35]) {
        canvas.drawLine(Offset(0, s * f),
            Offset(s * .5 * leaf.widthK, s * (f - .28)), vein);
        canvas.drawLine(Offset(0, s * f),
            Offset(-s * .5 * leaf.widthK, s * (f - .28)), vein);
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SkyPainter old) => old.isDark != isDark;
}
