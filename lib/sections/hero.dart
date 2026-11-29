import 'dart:math' as math;
import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:flutter/material.dart';
import '../core/data.dart';
import '../core/scenes3d.dart';
import '../core/theme.dart';
import '../core/widgets.dart';

class HeroSection extends StatelessWidget {
  final VoidCallback onProjects, onContact;
  final ScrollController scroll;
  const HeroSection(
      {super.key,
      required this.onProjects,
      required this.onContact,
      required this.scroll});

  @override
  Widget build(BuildContext context) {
    final r = Rx.of(context);
    final size = MediaQuery.sizeOf(context);
    final visual = Center(
      child: AnimatedBuilder(
        animation: scroll,
        // parallax: the core drifts slower than the page
        builder: (_, child) => Transform.translate(
          offset: Offset(0, scroll.hasClients ? scroll.offset * 0.16 : 0),
          child: child,
        ),
        child: HoloCore(
            size: r.mobile
                ? math.min(size.width - 40, 340)
                : math.min(560, size.width * 0.38)),
      ),
    );
    final text = _HeroText(onProjects: onProjects, onContact: onContact);

    return SectionWrap(
      minHeight: size.height,
      top: r.mobile ? 90 : 120,
      child: r.mobile
          ? Column(children: [visual, const SizedBox(height: 16), text])
          : Row(children: [
              Expanded(flex: 6, child: text),
              Expanded(flex: 5, child: visual),
            ]),
    );
  }
}

class _HeroText extends StatelessWidget {
  final VoidCallback onProjects, onContact;
  const _HeroText({required this.onProjects, required this.onContact});

  @override
  Widget build(BuildContext context) {
    final r = Rx.of(context);
    final m = r.mobile;
    final align = m ? CrossAxisAlignment.center : CrossAxisAlignment.start;
    final apps = kProjects.where((p) => p.type == 'Professional').length;
    final pkgs = kProjects.where((p) => p.type == 'Open Source').length;

    return Column(
      crossAxisAlignment: align,
      children: [
        Reveal(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: C.green.withOpacity(0.1),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: C.green.withOpacity(0.35)),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                      color: C.green, shape: BoxShape.circle)),
              const SizedBox(width: 8),
              Text('Available for new opportunities',
                  style: T.body(12.5, color: C.green, h: 1.2)),
            ]),
          ),
        ),
        const SizedBox(height: 26),
        Reveal(
            delayMs: 100,
            child: Text("Hi, I'm", style: T.mono(m ? 15 : 18, color: C.muted))),
        const SizedBox(height: 4),
        Reveal(
          delayMs: 180,
          child: GradientText(kName,
              style: T.display(m ? 46 : (r.tablet ? 64 : 80), h: 1.05)),
        ),
        const SizedBox(height: 12),
        Reveal(
          delayMs: 260,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('> ', style: T.mono(m ? 16 : 22, color: C.primary)),
              AnimatedTextKit(
                repeatForever: true,
                pause: const Duration(milliseconds: 1400),
                animatedTexts: [
                  for (final s in const [
                    'Flutter Engineer',
                    'AI & ML Engineer',
                    '3D Rendering Engineer',
                    'Full-Stack Developer',
                  ])
                    TypewriterAnimatedText(s,
                        textStyle: T.mono(m ? 16 : 22),
                        speed: const Duration(milliseconds: 70)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        Reveal(
          delayMs: 340,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Text(
              'I craft production-grade mobile apps, intelligent AI-powered '
              'experiences and immersive 3D worlds, from the first pixel to the app stores.',
              textAlign: m ? TextAlign.center : TextAlign.start,
              style: T.body(m ? 15 : 17.5),
            ),
          ),
        ),
        const SizedBox(height: 32),
        Reveal(
          delayMs: 420,
          child: Wrap(
            spacing: 14,
            runSpacing: 14,
            alignment: m ? WrapAlignment.center : WrapAlignment.start,
            children: [
              GradButton(
                  label: 'View Projects',
                  icon: Icons.rocket_launch_rounded,
                  onTap: onProjects),
              GradButton(
                  label: 'Download CV',
                  icon: Icons.download_rounded,
                  filled: false,
                  onTap: () => openUrl(kCv)),
              GradButton(
                  label: 'Let\'s Talk',
                  icon: Icons.chat_bubble_outline_rounded,
                  filled: false,
                  onTap: onContact),
            ],
          ),
        ),
        const SizedBox(height: 40),
        Reveal(
          delayMs: 500,
          child: Wrap(
            spacing: 36,
            runSpacing: 16,
            alignment: m ? WrapAlignment.center : WrapAlignment.start,
            children: [
              _Stat('$apps', 'Live Apps'),
              _Stat('$pkgs', 'pub.dev Packages'),
              _Stat('${kProjects.length}', 'Projects Built'),
            ],
          ),
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  final String v, l;
  const _Stat(this.v, this.l);
  @override
  Widget build(BuildContext context) => Column(children: [
        GradientText(v, style: T.display(30)),
        Text(l, style: T.body(12.5)),
      ]);
}
