import 'package:flutter/foundation.dart' show defaultTargetPlatform, TargetPlatform;
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'theme.dart';

Future<void> openUrl(String url) async {
  try {
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  } catch (_) {}
}

/// One shared scroll tick. Widgets listen to it only until they have done
/// their job, so there is no per-widget visibility polling.
class ScrollBus extends ChangeNotifier {
  ScrollBus._();
  static final ScrollBus i = ScrollBus._();
  void tick() => notifyListeners();
}

bool _inView(BuildContext context, double vh, {double margin = 0}) {
  final box = context.findRenderObject();
  if (box is! RenderBox || !box.attached || !box.hasSize) return false;
  final top = box.localToGlobal(Offset.zero).dy;
  return top < vh * 0.92 + margin && top + box.size.height > -margin;
}

/// Rebuilds once (and stays true) when the child scrolls into view.
class OnVisible extends StatefulWidget {
  final Widget Function(BuildContext, bool visible) builder;
  const OnVisible({super.key, required this.builder});
  @override
  State<OnVisible> createState() => _OnVisibleState();
}

class _OnVisibleState extends State<OnVisible> {
  bool _v = false;
  double _vh = 800;
  @override
  void initState() {
    super.initState();
    ScrollBus.i.addListener(_check);
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  @override
  void dispose() {
    ScrollBus.i.removeListener(_check);
    super.dispose();
  }

  void _check() {
    if (_v || !mounted) return;
    if (_inView(context, _vh)) {
      ScrollBus.i.removeListener(_check);
      setState(() => _v = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    _vh = MediaQuery.sizeOf(context).height;
    return widget.builder(context, _v);
  }
}

class Reveal extends StatefulWidget {
  final Widget child;
  final int delayMs;
  const Reveal({super.key, required this.child, this.delayMs = 0});
  @override
  State<Reveal> createState() => _RevealState();
}

class _RevealState extends State<Reveal> {
  bool _shown = false, _scheduled = false;
  double _vh = 800;
  @override
  void initState() {
    super.initState();
    ScrollBus.i.addListener(_check);
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  @override
  void dispose() {
    ScrollBus.i.removeListener(_check);
    super.dispose();
  }

  void _check() {
    if (_scheduled || !mounted) return;
    if (_inView(context, _vh)) {
      _scheduled = true;
      ScrollBus.i.removeListener(_check);
      Future.delayed(Duration(milliseconds: widget.delayMs), () {
        if (mounted) setState(() => _shown = true);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    _vh = MediaQuery.sizeOf(context).height;
    return AnimatedSlide(
      offset: _shown ? Offset.zero : const Offset(0, 0.12),
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOutCubic,
      child: AnimatedOpacity(
        opacity: _shown ? 1 : 0,
        duration: const Duration(milliseconds: 700),
        child: widget.child,
      ),
    );
  }
}

/// Stops a repeating controller while the child is scrolled off-screen.
class PauseWhenHidden extends StatefulWidget {
  final AnimationController controller;
  final Widget child;
  const PauseWhenHidden({super.key, required this.controller, required this.child});
  @override
  State<PauseWhenHidden> createState() => _PauseWhenHiddenState();
}

class _PauseWhenHiddenState extends State<PauseWhenHidden> {
  bool _on = true;
  double _vh = 800;
  @override
  void initState() {
    super.initState();
    ScrollBus.i.addListener(_check);
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  @override
  void dispose() {
    ScrollBus.i.removeListener(_check);
    super.dispose();
  }

  void _check() {
    if (!mounted) return;
    final v = _inView(context, _vh, margin: 120);
    if (v != _on) {
      _on = v;
      v ? widget.controller.repeat() : widget.controller.stop();
    }
  }

  @override
  Widget build(BuildContext context) {
    _vh = MediaQuery.sizeOf(context).height;
    return widget.child;
  }
}

class NeonDivider extends StatelessWidget {
  const NeonDivider({super.key});
  @override
  Widget build(BuildContext context) {
    final w = (MediaQuery.sizeOf(context).width * 0.6).clamp(180.0, 760.0);
    return OnVisible(
      builder: (_, v) => Center(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 1300),
          curve: Curves.easeOutCubic,
          height: 1.6,
          width: v ? w : 0,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
                colors: [Colors.transparent, C.cyan, C.primary, Colors.transparent]),
          ),
        ),
      ),
    );
  }
}

class GradientText extends StatelessWidget {
  final String text;
  final TextStyle style;
  final Gradient gradient;
  final TextAlign? align;
  const GradientText(this.text,
      {super.key, required this.style, this.gradient = C.grad, this.align});
  @override
  Widget build(BuildContext context) => ShaderMask(
        blendMode: BlendMode.srcIn,
        shaderCallback: (b) =>
            gradient.createShader(Rect.fromLTWH(0, 0, b.width, b.height)),
        child: Text(text,
            textAlign: align, style: style.copyWith(color: Colors.white)),
      );
}

class GlassCard extends StatefulWidget {
  final Widget child;
  final EdgeInsets padding;
  final Color glow;
  final VoidCallback? onTap;
  final double radius;
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(24),
    this.glow = C.primary,
    this.onTap,
    this.radius = 22,
  });
  @override
  State<GlassCard> createState() => _GlassCardState();
}

class _GlassCardState extends State<GlassCard> {
  bool _h = false;
  @override
  Widget build(BuildContext context) => RepaintBoundary(
        child: MouseRegion(
          onEnter: (_) => setState(() => _h = true),
          onExit: (_) => setState(() => _h = false),
          cursor: widget.onTap != null
              ? SystemMouseCursors.click
              : SystemMouseCursors.basic,
          child: GestureDetector(
            onTap: widget.onTap,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOut,
              transform: Matrix4.translationValues(0, _h ? -6 : 0, 0),
              padding: widget.padding,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(_h ? 0.07 : 0.04),
                borderRadius: BorderRadius.circular(widget.radius),
                border: Border.all(
                    color: widget.glow.withOpacity(_h ? 0.6 : 0.16)),
                boxShadow: _h
                    ? [
                        BoxShadow(
                            color: widget.glow.withOpacity(0.22),
                            blurRadius: 32,
                            offset: const Offset(0, 12))
                      ]
                    : null,
              ),
              child: widget.child,
            ),
          ),
        ),
      );
}

class SectionWrap extends StatelessWidget {
  final Widget child;
  final double minHeight;
  final double? top;
  const SectionWrap(
      {super.key, required this.child, this.minHeight = 0, this.top});
  @override
  Widget build(BuildContext context) {
    final r = Rx.of(context);
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 1280, minHeight: minHeight),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
              r.pad, top ?? (r.mobile ? 36 : 60), r.pad, r.mobile ? 36 : 60),
          child: child,
        ),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String eyebrow, title, highlight;
  final String? sub;
  final bool center;
  const SectionTitle({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.highlight,
    this.sub,
    this.center = false,
  });
  @override
  Widget build(BuildContext context) {
    final r = Rx.of(context);
    final size = r.mobile ? 32.0 : 48.0;
    return Column(
      crossAxisAlignment:
          center ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      children: [
        Text(eyebrow.toUpperCase(), style: T.mono(13).copyWith(letterSpacing: 3)),
        const SizedBox(height: 12),
        Wrap(
          alignment: center ? WrapAlignment.center : WrapAlignment.start,
          children: [
            Text('$title ', style: T.display(size)),
            GradientText(highlight, style: T.display(size)),
          ],
        ),
        const SizedBox(height: 14),
        OnVisible(
          builder: (_, v) => AnimatedContainer(
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeOutCubic,
            height: 3,
            width: v ? 72 : 0,
            decoration: BoxDecoration(
                gradient: C.grad, borderRadius: BorderRadius.circular(2)),
          ),
        ),
        if (sub != null) ...[
          const SizedBox(height: 14),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Text(sub!,
                textAlign: center ? TextAlign.center : TextAlign.start,
                style: T.body(r.mobile ? 14.5 : 16.5)),
          ),
        ],
      ],
    );
  }
}

class Pill extends StatelessWidget {
  final String text;
  final Color color;
  const Pill(this.text, {super.key, this.color = C.cyan});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withOpacity(0.35)),
        ),
        child: Text(text,
            style: T.body(11.5, color: color, w: FontWeight.w500, h: 1.2)),
      );
}

class GradButton extends StatefulWidget {
  final String label;
  final IconData? icon;
  final VoidCallback onTap;
  final bool filled;
  const GradButton(
      {super.key,
      required this.label,
      required this.onTap,
      this.icon,
      this.filled = true});
  @override
  State<GradButton> createState() => _GradButtonState();
}

class _GradButtonState extends State<GradButton> {
  bool _h = false;
  @override
  Widget build(BuildContext context) => MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _h = true),
        onExit: (_) => setState(() => _h = false),
        child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedScale(
            scale: _h ? 1.05 : 1,
            duration: const Duration(milliseconds: 180),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              decoration: BoxDecoration(
                gradient: widget.filled ? C.grad : null,
                borderRadius: BorderRadius.circular(40),
                border: widget.filled
                    ? null
                    : Border.all(color: Colors.white.withOpacity(0.25)),
                boxShadow: widget.filled
                    ? [
                        BoxShadow(
                            color: C.primary.withOpacity(_h ? 0.55 : 0.35),
                            blurRadius: 24,
                            offset: const Offset(0, 8))
                      ]
                    : null,
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                if (widget.icon != null) ...[
                  Icon(widget.icon, size: 18, color: Colors.white),
                  const SizedBox(width: 8),
                ],
                Text(widget.label,
                    style: T.body(14.5,
                        color: Colors.white, w: FontWeight.w600, h: 1.2)),
              ]),
            ),
          ),
        ),
      );
}


/// Cinematic section transitions. Every effect is transform + clip only
/// (no opacity layers, no blur), runs once, and the section itself sits behind
/// a RepaintBoundary, so the GPU just moves a cached texture.
enum SecFx { shutter, door, flipUp, iris }

class _FxClip extends CustomClipper<Path> {
  final SecFx fx;
  final double c; // 0..1 clip progress
  const _FxClip(this.fx, this.c);
  @override
  Path getClip(Size s) {
    final p = Path();
    if (c <= 0) return p; // fully hidden
    switch (fx) {
      case SecFx.shutter: // opens from the centre line outwards
        p.addRect(Rect.fromCenter(
            center: s.center(Offset.zero), width: s.width * c, height: s.height));
        break;
      case SecFx.door: // wipes left to right behind the swinging door
        p.addRect(Rect.fromLTWH(0, 0, s.width * (c * 1.5).clamp(0.0, 1.0), s.height));
        break;
      case SecFx.flipUp:
        p.addRect(Offset.zero & s);
        break;
      case SecFx.iris: // growing ellipse
        p.addOval(Rect.fromCenter(
            center: s.center(Offset.zero),
            width: s.width * 1.6 * c,
            height: s.height * 1.6 * c));
        break;
    }
    return p;
  }

  @override
  bool shouldReclip(covariant _FxClip o) => o.c != c || o.fx != fx;
}

/// True on phones and tablets (by screen width or OS). They get the light,
/// 2D version of the section transitions below (no 3D perspective, no path
/// clip), so the motion feels the same as on the web but stays smooth.
bool lowFx(BuildContext c) {
  final p = defaultTargetPlatform;
  return Rx.of(c).mobile ||
      p == TargetPlatform.android ||
      p == TargetPlatform.iOS;
}

/// Axis-aligned clip used on phones. A plain rect clip is far cheaper than
/// the anti-aliased path clip used on desktop.
class _RectFxClip extends CustomClipper<Rect> {
  final SecFx fx;
  final double c; // 0..1 clip progress
  const _RectFxClip(this.fx, this.c);
  @override
  Rect getClip(Size s) {
    switch (fx) {
      case SecFx.shutter: // opens from the centre line outwards
        return Rect.fromLTWH(s.width * (1 - c) / 2, 0, s.width * c, s.height);
      case SecFx.door: // wipes left to right
        return Rect.fromLTWH(
            0, 0, s.width * (c * 1.5).clamp(0.0, 1.0), s.height);
      case SecFx.flipUp:
      case SecFx.iris:
        return Offset.zero & s;
    }
  }

  @override
  bool shouldReclip(covariant _RectFxClip o) => o.c != c || o.fx != fx;
}

class SectionTransition extends StatefulWidget {
  final Widget child;
  final SecFx fx;
  const SectionTransition({super.key, required this.child, required this.fx});
  @override
  State<SectionTransition> createState() => _SectionTransitionState();
}

class _SectionTransitionState extends State<SectionTransition>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1500));
  late final Animation<double> _e =
      CurvedAnimation(parent: _c, curve: Curves.easeOutQuart);
  late final Animation<double> _clip = CurvedAnimation(
      parent: _c, curve: const Interval(0, 0.7, curve: Curves.easeInOutCubic));
  bool _started = false, _mob = false;
  double _vh = 800;

  @override
  void initState() {
    super.initState();
    ScrollBus.i.addListener(_check);
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _mob = lowFx(context);
    // "reduce motion" accessibility setting: show the section at once
    if (MediaQuery.disableAnimationsOf(context) && !_started) {
      _started = true;
      ScrollBus.i.removeListener(_check);
      _c.value = 1;
    }
  }

  @override
  void dispose() {
    ScrollBus.i.removeListener(_check);
    _c.dispose();
    super.dispose();
  }

  void _check() {
    if (_started || !mounted) return;
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return;
    // phones start a little earlier so the motion finishes as it enters view
    if (box.localToGlobal(Offset.zero).dy < _vh * (_mob ? 0.92 : 0.85)) {
      _started = true;
      ScrollBus.i.removeListener(_check);
      _c.duration = Duration(milliseconds: _mob ? 1000 : 1500);
      _c.forward();
    }
  }

  @override
  Widget build(BuildContext context) {
    _vh = MediaQuery.sizeOf(context).height;
    return _mob ? _buildMobile() : _buildDesktop();
  }

  // ---------------------------------------------------------------- phones
  // Everything scales / rotates from the TOP edge. Sections on a phone are
  // thousands of pixels tall, so scaling from the centre would shove the top
  // of the section hundreds of pixels off-screen.
  Widget _buildMobile() => AnimatedBuilder(
        animation: _c,
        child: widget.child,
        builder: (_, ch) {
          final e = _e.value, k = 1 - e;
          final done = _c.isCompleted;
          Matrix4 mtx;
          var al = Alignment.topCenter;
          switch (widget.fx) {
            case SecFx.shutter:
              final s = 1.06 - 0.06 * e;
              mtx = Matrix4.identity()
                ..translate(0.0, 36.0 * k)
                ..scale(s, s, 1.0);
              break;
            case SecFx.door:
              final s = 0.95 + 0.05 * e;
              mtx = Matrix4.identity()
                ..translate(-70.0 * k, 24.0 * k)
                ..scale(s, s, 1.0);
              al = Alignment.topLeft;
              break;
            case SecFx.flipUp:
              final s = 0.94 + 0.06 * e;
              mtx = Matrix4.identity()
                ..translate(0.0, 120.0 * k)
                ..scale(s, s, 1.0);
              break;
            case SecFx.iris:
              final s = 0.9 + 0.1 * e;
              mtx = Matrix4.identity()
                ..translate(0.0, 60.0 * k)
                ..rotateZ(0.03 * k)
                ..scale(s, s, 1.0);
              break;
          }
          return Transform(
            transform: mtx,
            alignment: al,
            child: ClipRect(
              clipper: _RectFxClip(widget.fx, _clip.value),
              clipBehavior: done ? Clip.none : Clip.hardEdge,
              child: ch,
            ),
          );
        },
      );

  // --------------------------------------------------------------- desktop
  Widget _buildDesktop() {
    final m = Rx.of(context).mobile ? 0.55 : 1.0;
    return AnimatedBuilder(
      animation: _c,
      child: widget.child,
      builder: (_, ch) {
        final k = 1 - _e.value, e = _e.value;
        final done = _c.isCompleted;
        Matrix4 mtx;
        var al = Alignment.center;
        switch (widget.fx) {
          case SecFx.shutter:
            final s = 1.2 - 0.2 * e;
            mtx = Matrix4.identity()
              ..rotateZ(-0.06 * k * m)
              ..scale(s, s, 1.0);
            break;
          case SecFx.door:
            mtx = Matrix4.identity()
              ..setEntry(3, 2, 0.0012)
              ..translate(-140.0 * k * m, 0.0)
              ..rotateY(-1.15 * k)
              ..scale(0.85 + 0.15 * e, 0.85 + 0.15 * e, 1.0);
            al = Alignment.centerLeft;
            break;
          case SecFx.flipUp:
            mtx = Matrix4.identity()
              ..setEntry(3, 2, 0.0010)
              ..translate(0.0, 240.0 * k * m)
              ..rotateX(1.2 * k);
            al = Alignment.topCenter;
            break;
          case SecFx.iris:
            final s = 0.72 + 0.28 * e;
            mtx = Matrix4.identity()
              ..rotateZ(0.10 * k * m)
              ..scale(s, s, 1.0);
            break;
        }
        return Transform(
          transform: mtx,
          alignment: al,
          child: ClipPath(
            clipper: _FxClip(widget.fx, _clip.value),
            clipBehavior: done ? Clip.none : Clip.hardEdge,
            child: ch,
          ),
        );
      },
    );
  }
}