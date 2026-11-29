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
              r.pad, top ?? (r.mobile ? 64 : 110), r.pad, r.mobile ? 64 : 110),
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
        Text('// $eyebrow', style: T.mono(13)),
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
