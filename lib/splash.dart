import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'core/background.dart';
import 'core/theme.dart';
import 'core/widgets.dart';
import 'home_page.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 2600))
        ..forward();

  @override
  void initState() {
    super.initState();
    _c.addStatusListener((s) {
      if (s == AnimationStatus.completed) _go();
    });
  }

  // Fonts are fetched here, behind the splash, so the first scroll never janks.
  Future<void> _go() async {
    try {
      await GoogleFonts.pendingFonts([
        T.display(10),
        T.display(10, w: FontWeight.w500),
        T.display(10, w: FontWeight.w600),
        T.body(10),
        T.body(10, w: FontWeight.w500),
        T.body(10, w: FontWeight.w600),
        T.mono(10),
      ]).timeout(const Duration(seconds: 4));
    } catch (_) {}
    if (!mounted) return;
    Navigator.of(context).pushReplacement(PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 700),
      pageBuilder: (_, __, ___) => const HomePage(),
      transitionsBuilder: (_, a, __, child) =>
          FadeTransition(opacity: a, child: child),
    ));
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: C.bg,
        body: Stack(fit: StackFit.expand, children: [
          const AmbientBackground(),
          Center(
            child: AnimatedBuilder(
              animation: _c,
              builder: (_, __) => Column(mainAxisSize: MainAxisSize.min, children: [
                Transform.rotate(
                  angle: _c.value * 2 * math.pi,
                  child: Container(
                    width: 110,
                    height: 110,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: SweepGradient(colors: [
                        C.primary, C.cyan, C.pink, C.primary,
                      ]),
                      boxShadow: [
                        BoxShadow(color: C.primary.withOpacity(0.5), blurRadius: 40)
                      ],
                    ),
                    child: Center(
                      child: Transform.rotate(
                        angle: -_c.value * 2 * math.pi,
                        child: Container(
                          width: 98,
                          height: 98,
                          decoration: const BoxDecoration(
                              color: C.bg, shape: BoxShape.circle),
                          alignment: Alignment.center,
                          child: GradientText('DP', style: T.display(38)),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                Text('DHANUSH PB',
                    style: T.display(22, w: FontWeight.w600).copyWith(letterSpacing: 6)),
                const SizedBox(height: 22),
                SizedBox(
                  width: 220,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: _c.value,
                      minHeight: 4,
                      backgroundColor: Colors.white.withOpacity(0.1),
                      valueColor: const AlwaysStoppedAnimation(C.cyan),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text('Initializing neural core... ${(_c.value * 100).round()}%',
                    style: T.mono(12, color: C.muted)),
              ]),
            ),
          ),
        ]),
      );
}
