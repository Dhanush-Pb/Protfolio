import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'theme.dart';

class AmbientBackground extends StatefulWidget {
  const AmbientBackground({super.key});
  @override
  State<AmbientBackground> createState() => _AmbientBackgroundState();
}

class _AmbientBackgroundState extends State<AmbientBackground>
    with SingleTickerProviderStateMixin {
  final ValueNotifier<double> _t = ValueNotifier<double>(0);
  late final Ticker _ticker;
  Duration _last = Duration.zero;

  @override
  void initState() {
    super.initState();
    // Throttled to ~30fps: the network drifts slowly, so this is invisible
    // to the eye but halves the paint cost.
    _ticker = createTicker((e) {
      if ((e - _last).inMilliseconds < 33) return;
      _last = e;
      _t.value = (e.inMilliseconds % 60000) / 60000;
    })..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final count = Rx.of(context).mobile ? 26 : 46;
    return Stack(fit: StackFit.expand, children: [
      const RepaintBoundary(
        child: Stack(fit: StackFit.expand, children: [
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF05060F), Color(0xFF080B1F), Color(0xFF05060F)],
              ),
            ),
          ),
          Positioned(top: -220, right: -180, child: _Glow(C.primary, 700)),
          Positioned(bottom: -260, left: -200, child: _Glow(C.cyan, 650)),
        ]),
      ),
      RepaintBoundary(
        child: CustomPaint(
          painter: _NetPainter(_t, count),
          size: Size.infinite,
          willChange: true,
        ),
      ),
    ]);
  }
}

class _Glow extends StatelessWidget {
  final Color color;
  final double size;
  const _Glow(this.color, this.size);
  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
                colors: [color.withOpacity(0.16), Colors.transparent]),
          ),
        ),
      );
}

class _P {
  final double bx, by, ax, ay, ph;
  final int k;
  const _P(this.bx, this.by, this.ax, this.ay, this.ph, this.k);
}

class _NetPainter extends CustomPainter {
  final ValueNotifier<double> t;
  final int count;
  _NetPainter(this.t, this.count) : super(repaint: t);

  static final List<_P> _pts = () {
    final r = math.Random(11);
    return List.generate(
        46,
        (i) => _P(r.nextDouble(), r.nextDouble(), 12 + r.nextDouble() * 30,
            12 + r.nextDouble() * 30, r.nextDouble() * 6.283, 1 + r.nextInt(3)));
  }();

  final Paint _line = Paint()
    ..strokeWidth = 0.8
    ..style = PaintingStyle.stroke;
  final Paint _dot = Paint()
    ..strokeWidth = 3.4
    ..strokeCap = StrokeCap.round;

  @override
  void paint(Canvas canvas, Size size) {
    final tv = t.value * 2 * math.pi;
    final n = math.min(count, _pts.length);
    final xs = List<double>.filled(n, 0);
    final ys = List<double>.filled(n, 0);
    for (var i = 0; i < n; i++) {
      final p = _pts[i];
      xs[i] = p.bx * size.width + math.cos(tv * p.k + p.ph) * p.ax;
      ys[i] = p.by * size.height + math.sin(tv * p.k + p.ph) * p.ay;
    }
    // Lines are batched into 3 opacity buckets: 3 draw calls instead of ~1000.
    final weak = <double>[], mid = <double>[], strong = <double>[];
    for (var i = 0; i < n; i++) {
      for (var j = i + 1; j < n; j++) {
        final dx = xs[i] - xs[j], dy = ys[i] - ys[j];
        final d2 = dx * dx + dy * dy;
        if (d2 >= 19600) continue;
        final b = d2 < 4900 ? strong : (d2 < 11025 ? mid : weak);
        b..add(xs[i])..add(ys[i])..add(xs[j])..add(ys[j]);
      }
    }
    void draw(List<double> b, double o) {
      if (b.isEmpty) return;
      _line.color = C.cyan.withOpacity(o);
      canvas.drawRawPoints(ui.PointMode.lines, Float32List.fromList(b), _line);
    }

    draw(weak, 0.045);
    draw(mid, 0.09);
    draw(strong, 0.15);

    final a = <double>[], b = <double>[];
    for (var i = 0; i < n; i++) {
      (i.isEven ? a : b)..add(xs[i])..add(ys[i]);
    }
    _dot.color = C.cyan.withOpacity(0.5);
    canvas.drawRawPoints(ui.PointMode.points, Float32List.fromList(a), _dot);
    _dot.color = C.primary.withOpacity(0.55);
    canvas.drawRawPoints(ui.PointMode.points, Float32List.fromList(b), _dot);
  }

  @override
  bool shouldRepaint(covariant _NetPainter old) => old.count != count;
}
