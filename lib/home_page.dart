import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'core/background.dart';
import 'core/theme.dart';
import 'core/widgets.dart';
import 'sections/about.dart';
import 'sections/contact.dart';
import 'sections/hero.dart';
import 'sections/projects.dart';
import 'sections/skills.dart';

class _Nav {
  final String label;
  final IconData icon;
  const _Nav(this.label, this.icon);
}

const _items = [
  _Nav('Home', Icons.home_rounded),
  _Nav('About', Icons.person_rounded),
  _Nav('Skills', Icons.auto_awesome_rounded),
  _Nav('Projects', Icons.rocket_launch_rounded),
  _Nav('Contact', Icons.mail_rounded),
];

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with TickerProviderStateMixin {
  final _sc = ScrollController();
  final _keys = List.generate(_items.length, (_) => GlobalKey());
  final _progress = ValueNotifier<double>(0);
  int _active = 0;
  bool _showTop = false;

  // inertia scrolling for mouse wheels on desktop web
  late final Ticker _ticker;
  late final AnimationController _streak = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 750));
  double _target = 0;

  @override
  void initState() {
    super.initState();
    _sc.addListener(_onScroll);
    _ticker = createTicker(_tick);
    WidgetsBinding.instance.addPostFrameCallback((_) => ScrollBus.i.tick());
  }

  @override
  void dispose() {
    _ticker.dispose();
    _streak.dispose();
    _sc.dispose();
    _progress.dispose();
    super.dispose();
  }

  void _tick(Duration _) {
    if (!_sc.hasClients) return;
    final cur = _sc.offset;
    final d = _target - cur;
    if (d.abs() < 0.4) {
      _sc.jumpTo(_target);
      _ticker.stop();
      return;
    }
    _sc.jumpTo(cur + d * 0.14);
  }

  void _onWheel(PointerSignalEvent e) {
    if (e is! PointerScrollEvent || !_sc.hasClients) return;
    if (!_ticker.isActive) _target = _sc.offset;
    _target = (_target + e.scrollDelta.dy)
        .clamp(0.0, _sc.position.maxScrollExtent)
        .toDouble();
    if (!_ticker.isActive) _ticker.start();
  }

  void _onScroll() {
    if (!_ticker.isActive) _target = _sc.offset;
    ScrollBus.i.tick();
    final max = _sc.position.maxScrollExtent;
    _progress.value = max > 0 ? (_sc.offset / max).clamp(0.0, 1.0) : 0;
    final vh = MediaQuery.sizeOf(context).height;
    var a = 0;
    for (var i = 0; i < _keys.length; i++) {
      final box = _keys[i].currentContext?.findRenderObject() as RenderBox?;
      if (box == null || !box.attached) continue;
      if (box.localToGlobal(Offset.zero).dy <= vh * 0.4) a = i;
    }
    final top = _sc.offset > 600;
    if (a != _active &&
        a > 0 &&
        !lowFx(context) &&
        !MediaQuery.disableAnimationsOf(context)) {
      _streak.forward(from: 0); // neon sweep on section change
    }
    if (a != _active || top != _showTop) {
      setState(() {
        _active = a;
        _showTop = top;
      });
    }
  }

  void _goTo(int i) {
    final ctx = _keys[i].currentContext;
    if (ctx == null) return;
    _ticker.stop();
    Scrollable.ensureVisible(ctx,
        duration: const Duration(milliseconds: 850),
        curve: Curves.easeInOutCubic);
  }

  static const _fx = [
    SecFx.shutter, // unused (hero has its own scroll effect)
    SecFx.shutter, // About: shutter opens from centre
    SecFx.door, // Skills: 3D door swing
    SecFx.flipUp, // Projects: 3D flip up from below
    SecFx.iris, // Contact: iris reveal
  ];

  Widget _wrap(int i, Widget s) {
    final body = RepaintBoundary(child: s);
    if (i == 0) {
      // hero recedes slightly as you scroll away (transform only, no opacity)
      return AnimatedBuilder(
        animation: _sc,
        child: body,
        builder: (ctx, ch) {
          final vh = MediaQuery.sizeOf(ctx).height;
          final p = _sc.hasClients ? (_sc.offset / vh).clamp(0.0, 1.0) : 0.0;
          return Transform.scale(
              scale: 1 - 0.07 * p, alignment: Alignment.bottomCenter, child: ch);
        },
      );
    }
    return SectionTransition(fx: _fx[i], child: body);
  }

  @override
  Widget build(BuildContext context) {
    final mobile = Rx.of(context).mobile;
    final smoothWheel = kIsWeb && !mobile;
    final sections = <Widget>[
      HeroSection(
          scroll: _sc,
          onProjects: () => _goTo(3),
          onContact: () => _goTo(4)),
      const AboutSection(),
      const SkillsSection(),
      const ProjectsSection(),
      const ContactSection(),
    ];

    return Scaffold(
      body: Stack(children: [
        const Positioned.fill(child: AmbientBackground()),
        Listener(
          onPointerSignal: smoothWheel ? _onWheel : null,
          child: SingleChildScrollView(
            controller: _sc,
            physics: smoothWheel ? const NeverScrollableScrollPhysics() : null,
            child: Column(children: [
              for (var i = 0; i < sections.length; i++) ...[
                Container(key: _keys[i], child: _wrap(i, sections[i])),
                if (i < sections.length - 1) const NeonDivider(),
              ],
            ]),
          ),
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: AnimatedBuilder(
              animation: _streak,
              builder: (_, __) {
                final v = _streak.value;
                if (v == 0 || v == 1) return const SizedBox.shrink();
                final x = -2.1 + 5.2 * Curves.easeInOutCubic.transform(v);
                return Align(
                  alignment: Alignment(x, 0),
                  child: FractionallySizedBox(
                    widthFactor: 0.35,
                    heightFactor: 1,
                    child: const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: [
                          Color(0x0000D4FF),
                          Color(0x2E00D4FF),
                          Color(0x426C63FF),
                          Color(0x0000D4FF),
                        ]),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: ValueListenableBuilder<double>(
            valueListenable: _progress,
            builder: (_, v, __) => Align(
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: v,
                child: Container(
                    height: 3,
                    decoration: const BoxDecoration(gradient: C.grad)),
              ),
            ),
          ),
        ),
        if (!mobile)
          Positioned(
            top: 18,
            left: 24,
            right: 24,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1100),
                child: _TopNav(
                    active: _active, onTap: _goTo, onHire: () => _goTo(4)),
              ),
            ),
          ),
        if (mobile)
          Positioned(
            bottom: 18,
            left: 0,
            right: 0,
            child: SafeArea(
                top: false,
                child: Center(child: _BottomNav(active: _active, onTap: _goTo))),
          ),
        if (_showTop)
          Positioned(
            right: 20,
            bottom: mobile ? 100 : 28,
            child: FloatingActionButton.small(
              backgroundColor: C.primary,
              onPressed: () {
                _ticker.stop();
                _sc.animateTo(0,
                    duration: const Duration(milliseconds: 900),
                    curve: Curves.easeInOutCubic);
              },
              child: const Icon(Icons.keyboard_arrow_up_rounded,
                  color: Colors.white),
            ),
          ),
      ]),
    );
  }
}

// Navs use a solid translucent fill instead of BackdropFilter blur,
// which is the single most expensive widget on Flutter web.
class _TopNav extends StatelessWidget {
  final int active;
  final ValueChanged<int> onTap;
  final VoidCallback onHire;
  const _TopNav(
      {required this.active, required this.onTap, required this.onHire});

  @override
  Widget build(BuildContext context) => RepaintBoundary(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
          decoration: BoxDecoration(
            color: const Color(0xE60A0D1F),
            borderRadius: BorderRadius.circular(40),
            border: Border.all(color: Colors.white.withOpacity(0.1)),
          ),
          child: Row(children: [
            GestureDetector(
              onTap: () => onTap(0),
              child: MouseRegion(
                cursor: SystemMouseCursors.click,
                child: Row(children: [
                  Container(
                    width: 38,
                    height: 38,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                        gradient: C.grad,
                        borderRadius: BorderRadius.circular(12)),
                    child: Text('DP', style: T.display(15, color: Colors.white)),
                  ),
                  const SizedBox(width: 12),
                  Text('Dhanush', style: T.display(20)),
                ]),
              ),
            ),
            const Spacer(),
            for (var i = 0; i < _items.length; i++)
              MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  onTap: () => onTap(i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: i == active
                          ? Colors.white.withOpacity(0.12)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Text(_items[i].label,
                        style: T.body(14,
                            color: i == active ? C.text : C.muted,
                            w: FontWeight.w600,
                            h: 1.2)),
                  ),
                ),
              ),
            const SizedBox(width: 12),
            GradButton(label: 'Hire me', onTap: onHire),
          ]),
        ),
      );
}

class _BottomNav extends StatelessWidget {
  final int active;
  final ValueChanged<int> onTap;
  const _BottomNav({required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) => RepaintBoundary(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xF2080A18),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: Colors.white.withOpacity(0.1)),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            for (var i = 0; i < _items.length; i++)
              GestureDetector(
                onTap: () => onTap(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  padding: EdgeInsets.symmetric(
                      horizontal: i == active ? 14 : 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: i == active
                        ? C.primary.withOpacity(0.3)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(_items[i].icon,
                        size: 20, color: i == active ? C.text : C.muted),
                    if (i == active) ...[
                      const SizedBox(width: 6),
                      Text(_items[i].label,
                          style: T.body(12,
                              color: C.text, w: FontWeight.w600, h: 1.2)),
                    ],
                  ]),
                ),
              ),
          ]),
        ),
      );
}