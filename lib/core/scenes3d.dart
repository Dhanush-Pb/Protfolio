import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'theme.dart';
import 'widgets.dart';

/// Rotates a unit-space point, applies perspective, returns [x, y, z].
List<double> _proj(List<double> p, double ay, double ax, double r, Offset c) {
  final x1 = p[0] * math.cos(ay) + p[2] * math.sin(ay);
  final z1 = -p[0] * math.sin(ay) + p[2] * math.cos(ay);
  final y2 = p[1] * math.cos(ax) - z1 * math.sin(ax);
  final z2 = p[1] * math.sin(ax) + z1 * math.cos(ax);
  final s = 3 / (3 - z2);
  return [c.dx + x1 * r * s, c.dy + y2 * r * s, z2];
}

final List<List<double>> _icoV = () {
  final p = (1 + math.sqrt(5)) / 2;
  final l = math.sqrt(1 + p * p);
  final raw = <List<double>>[
    [-1, p, 0], [1, p, 0], [-1, -p, 0], [1, -p, 0],
    [0, -1, p], [0, 1, p], [0, -1, -p], [0, 1, -p],
    [p, 0, -1], [p, 0, 1], [-p, 0, -1], [-p, 0, 1],
  ];
  return raw.map((e) => [e[0] / l, e[1] / l, e[2] / l]).toList();
}();

final List<List<int>> _icoE = () {
  final p = (1 + math.sqrt(5)) / 2;
  final edge = 2 / math.sqrt(1 + p * p);
  final out = <List<int>>[];
  for (var i = 0; i < _icoV.length; i++) {
    for (var j = i + 1; j < _icoV.length; j++) {
      final a = _icoV[i], b = _icoV[j];
      final d = math.sqrt(math.pow(a[0] - b[0], 2) +
          math.pow(a[1] - b[1], 2) +
          math.pow(a[2] - b[2], 2));
      if ((d - edge).abs() < 0.01) out.add([i, j]);
    }
  }
  return out;
}();

class HoloCore extends StatefulWidget {
  final double size;
  const HoloCore({super.key, required this.size});
  @override
  State<HoloCore> createState() => _HoloCoreState();
}

class _HoloCoreState extends State<HoloCore>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(seconds: 24))
        ..repeat();
  final ValueNotifier<double> _drag = ValueNotifier<double>(0);
  @override
  void dispose() {
    _c.dispose();
    _drag.dispose();
    super.dispose();
  }

  Widget _chip(double x, double y, double phase, IconData i, String l, Color c) =>
      Align(
        alignment: Alignment(x, y),
        child: AnimatedBuilder(
          animation: _c,
          child: _FloatChip(i, l, c),
          builder: (_, ch) => Transform.translate(
            offset: Offset(0, math.sin(_c.value * 4 * math.pi + phase) * 10),
            child: ch,
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final s = widget.size;
    return PauseWhenHidden(
      controller: _c,
      child: GestureDetector(
        onHorizontalDragUpdate: (d) => _drag.value += d.delta.dx * 0.012,
        child: SizedBox(
          width: s,
          height: s,
          child: Stack(children: [
            Positioned.fill(
              child: RepaintBoundary(
                child: CustomPaint(painter: _CorePainter(_c, _drag)),
              ),
            ),
            _chip(-0.92, -0.45, 0, Icons.flutter_dash, 'Flutter', C.green),
            _chip(0.95, -0.15, 1, Icons.hub_rounded, 'ML', C.cyan),
            _chip(-0.78, 0.72, 2, Icons.view_in_ar, '3D', C.pink),
           _chip(0.75, 0.85, 3, Icons.psychology, 'AI', C.primary),
                

          ]),
        ),
      ),
    );
  }
}

class _FloatChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  const _FloatChip(this.icon, this.label, this.color);
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: C.card.withOpacity(0.85),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withOpacity(0.5)),
          boxShadow: [BoxShadow(color: color.withOpacity(0.3), blurRadius: 18)],
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Text(label, style: T.mono(12, color: C.text)),
        ]),
      );
}

class _CorePainter extends CustomPainter {
  final AnimationController c;
  final ValueNotifier<double> drag;
  _CorePainter(this.c, this.drag) : super(repaint: Listenable.merge([c, drag]));

  Paint? _glow;
  Size? _glowSize;
  final Paint _stroke = Paint()..style = PaintingStyle.stroke;
  final Paint _fill = Paint();

  @override
  void paint(Canvas canvas, Size size) {
    final t = c.value;
    final c0 = size.center(Offset.zero);
    final r = size.width * 0.28;
    if (_glow == null || _glowSize != size) {
      _glowSize = size;
      _glow = Paint()
        ..shader = RadialGradient(colors: [
          C.primary.withOpacity(0.35),
          C.cyan.withOpacity(0.07),
          Colors.transparent,
        ]).createShader(Rect.fromCircle(center: c0, radius: r * 1.8));
    }
    canvas.drawCircle(c0, r * 1.8, _glow!);
    final ay = t * 2 * math.pi + drag.value;
    final ax = 0.5 + math.sin(t * 2 * math.pi) * 0.25;
    _rings(canvas, c0, r, ay, ax, t);
    _ico(canvas, c0, r, ay, ax, C.cyan, 1.4);
    _ico(canvas, c0, r * 0.5, -ay * 2, ax * 1.4, C.primary, 1.2);
    // core: two soft discs instead of a per-frame blur filter
    _fill.color = Colors.white.withOpacity(0.18);
    canvas.drawCircle(c0, r * 0.16, _fill);
    _fill.color = Colors.white.withOpacity(0.9);
    canvas.drawCircle(c0, r * 0.07, _fill);
  }

  void _ico(Canvas canvas, Offset c0, double r, double ay, double ax, Color col,
      double w) {
    final pts = _icoV.map((p) => _proj(p, ay, ax, r, c0)).toList();
    _stroke.strokeWidth = w;
    for (final e in _icoE) {
      final a = pts[e[0]], b = pts[e[1]];
      final depth = ((a[2] + b[2]) / 2 + 1) / 2;
      _stroke.color = col.withOpacity(0.18 + 0.6 * depth);
      canvas.drawLine(Offset(a[0], a[1]), Offset(b[0], b[1]), _stroke);
    }
    for (final p in pts) {
      final depth = (p[2] + 1) / 2;
      _fill.color = col.withOpacity(0.3 + 0.7 * depth);
      canvas.drawCircle(Offset(p[0], p[1]), 1.8 + 2.2 * depth, _fill);
    }
  }

  void _rings(Canvas canvas, Offset c0, double r, double ay, double ax, double t) {
    for (var k = 0; k < 3; k++) {
      final ray = ay * (0.3 + k * 0.2) + k;
      final rax = ax + k * 0.9;
      final path = Path();
      for (var i = 0; i <= 72; i++) {
        final a = i / 72 * 2 * math.pi;
        final q = _proj([math.cos(a), 0, math.sin(a)], ray, rax, r * 1.5, c0);
        i == 0 ? path.moveTo(q[0], q[1]) : path.lineTo(q[0], q[1]);
      }
      _stroke
        ..strokeWidth = 0.9
        ..color = (k == 1 ? C.pink : C.primary).withOpacity(0.28);
      canvas.drawPath(path, _stroke);
      final a = t * 2 * math.pi * (k + 1);
      final q = _proj([math.cos(a), 0, math.sin(a)], ray, rax, r * 1.5, c0);
      _fill.color = Colors.white.withOpacity(0.25);
      canvas.drawCircle(Offset(q[0], q[1]), 7, _fill);
      _fill.color = Colors.white;
      canvas.drawCircle(Offset(q[0], q[1]), 3.2, _fill);
    }
  }

  @override
  bool shouldRepaint(covariant _CorePainter o) => false;
}

/// The whole sphere is drawn on one canvas (cached text, no widget rebuilds).
class SkillSphere extends StatefulWidget {
  final List<String> items;
  final double size;
  const SkillSphere({super.key, required this.items, required this.size});
  @override
  State<SkillSphere> createState() => _SkillSphereState();
}

class _SkillSphereState extends State<SkillSphere>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(seconds: 60))
        ..repeat();
  final ValueNotifier<double> _drag = ValueNotifier<double>(0);
  late final List<List<TextPainter>> _tp;

  @override
  void initState() {
    super.initState();
    // 5 pre-laid-out opacity levels per label, so painting never lays out text.
    _tp = [
      for (final s in widget.items)
        [
          for (var l = 0; l < 5; l++)
            TextPainter(
              text: TextSpan(
                  text: s, style: T.mono(12, color: C.text.withOpacity(0.35 + 0.65 * l / 4))),
              textDirection: TextDirection.ltr,
            )..layout(),
        ],
    ];
  }

  @override
  void dispose() {
    _c.dispose();
    _drag.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PauseWhenHidden(
        controller: _c,
        child: GestureDetector(
          onHorizontalDragUpdate: (d) => _drag.value += d.delta.dx * 0.012,
          child: SizedBox(
            width: widget.size,
            height: widget.size,
            child: RepaintBoundary(
              child: CustomPaint(painter: _SpherePainter(_c, _drag, _tp)),
            ),
          ),
        ),
      );
}

class _SpherePainter extends CustomPainter {
  final AnimationController c;
  final ValueNotifier<double> drag;
  final List<List<TextPainter>> tp;
  _SpherePainter(this.c, this.drag, this.tp)
      : super(repaint: Listenable.merge([c, drag]));

  static const _cols = [C.cyan, C.primary, C.pink, C.green];
  Paint? _bg;
  Size? _bgSize;
  final Paint _p = Paint();
  final Paint _b = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1;

  @override
  void paint(Canvas canvas, Size size) {
    final n = tp.length;
    final r = size.width * 0.38;
    final ctr = size.center(Offset.zero);
    if (_bg == null || _bgSize != size) {
      _bgSize = size;
      _bg = Paint()
        ..shader = RadialGradient(
                colors: [C.primary.withOpacity(0.14), Colors.transparent])
            .createShader(Rect.fromCircle(center: ctr, radius: r));
    }
    canvas.drawCircle(ctr, r, _bg!);
    _b.color = C.cyan.withOpacity(0.08);
    canvas.drawCircle(ctr, r, _b);

    final ay = c.value * 2 * math.pi + drag.value;
    final pos = List<List<double>>.generate(n, (i) {
      final y = n == 1 ? 0.0 : 1 - (i / (n - 1)) * 2;
      final rad = math.sqrt(1 - y * y);
      final th = math.pi * (3 - math.sqrt(5)) * i;
      final q = _proj([math.cos(th) * rad, y, math.sin(th) * rad], ay, 0.35, r, ctr);
      return [q[0], q[1], q[2], i.toDouble()];
    })..sort((a, b) => a[2].compareTo(b[2]));

    for (final q in pos) {
      final i = q[3].toInt();
      final depth = (q[2] + 1) / 2;
      final op = 0.25 + 0.75 * depth;
      final col = _cols[i % _cols.length];
      final lvl = (depth * 4).round().clamp(0, 4);
      final t = tp[i][lvl];
      final w = t.width + 24, h = t.height + 12;
      canvas.save();
      canvas.translate(q[0], q[1]);
      canvas.scale(0.7 + 0.5 * depth);
      final rr = RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset.zero, width: w, height: h),
          Radius.circular(h / 2));
      _p.color = col.withOpacity(0.12 * op / 0.6);
      canvas.drawRRect(rr, _p);
      _b.color = col.withOpacity(0.5 * op);
      canvas.drawRRect(rr, _b);
      t.paint(canvas, Offset(-t.width / 2, -t.height / 2));
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _SpherePainter o) => false;
}
