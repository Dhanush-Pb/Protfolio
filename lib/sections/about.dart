import 'package:flutter/material.dart';
import '../core/data.dart';
import '../core/theme.dart';
import '../core/widgets.dart';

class AboutSection extends StatelessWidget {
  const AboutSection({super.key});

  @override
  Widget build(BuildContext context) {
    final r = Rx.of(context);
    final story = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Reveal(
          child: SectionTitle(
              eyebrow: 'about', title: 'Relentless', highlight: 'Growth'),
        ),
        const SizedBox(height: 26),
        Reveal(
          delayMs: 100,
          child: Text(
            "I'm Dhanush, a Software Engineer from Bangalore. I ship Flutter products to "
            'Google Play and the Amazon Appstore, publish open-source packages on pub.dev, '
            'and I build AI/ML systems with Python, TensorFlow and Keras plus real-time 3D experiences with Flutter Scene.',
            style: T.body(r.mobile ? 15 : 17, color: C.text.withOpacity(0.85)),
          ),
        ),
        const SizedBox(height: 16),
        Reveal(
          delayMs: 180,
          child: Text(
            'Becoming an engineer was never a matter of chance. It came from consistent '
            'learning, stepping outside my comfort zone and balancing responsibilities '
            'while still showing up to build every single day.',
            style: T.body(r.mobile ? 15 : 17),
          ),
        ),
        const SizedBox(height: 28),
        Reveal(
          delayMs: 260,
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
            decoration: BoxDecoration(
              border: const Border(left: BorderSide(color: C.primary, width: 3)),
              color: C.primary.withOpacity(0.07),
              borderRadius: const BorderRadius.only(
                  topRight: Radius.circular(14), bottomRight: Radius.circular(14)),
            ),
            child: Text(
              'Take risks, embrace the unknown and keep pushing forward. That is how real success is built.',
              style: T.display(r.mobile ? 16 : 19, w: FontWeight.w500, h: 1.4),
            ),
          ),
        ),
      ],
    );

    final pillars = Column(children: const [
      Reveal(
          child: _Pillar(Icons.phone_android_rounded, 'Mobile Engineering',
              'Flutter apps with clean architecture, smooth animation and store-ready polish.', C.cyan)),
      SizedBox(height: 16),
      Reveal(
          delayMs: 100,
          child: _Pillar(Icons.psychology_rounded, 'AI & Machine Learning',
              'Python, TensorFlow and Keras models, LLM-powered features and smart UX.', C.primary)),
      SizedBox(height: 16),
      Reveal(
          delayMs: 200,
          child: _Pillar(Icons.view_in_ar_rounded, '3D & Rendering',
              'Real-time 3D rendering with Flutter Scene, plus Unreal Engine gameplay work.', C.pink)),
    ]);

    final stats = Wrap(
      spacing: 18,
      runSpacing: 18,
      children: [
        const _Count(kAppsStat, 'Apps Published', suffix: '+'),
        _Count(kProjects.where((p) => p.type == 'Open Source').length, 'pub.dev Packages'),
        const _Count(kProjectsStat, 'Projects Built', suffix: '+'),
        const _Count(3, 'Tech Domains'),
      ],
    );

    return SectionWrap(
      child: Column(children: [
        r.mobile
            ? Column(children: [story, const SizedBox(height: 36), pillars])
            : Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(flex: 5, child: story),
                const SizedBox(width: 56),
                Expanded(flex: 4, child: pillars),
              ]),
        const SizedBox(height: 56),
        Reveal(child: Align(alignment: Alignment.centerLeft, child: stats)),
      ]),
    );
  }
}

class _Pillar extends StatelessWidget {
  final IconData icon;
  final String title, desc;
  final Color color;
  const _Pillar(this.icon, this.title, this.desc, this.color);
  @override
  Widget build(BuildContext context) => GlassCard(
        glow: color,
        padding: const EdgeInsets.all(20),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(14)),
            child: Icon(icon, color: color, size: 26),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: T.display(17.5)),
              const SizedBox(height: 4),
              Text(desc, style: T.body(13.5)),
            ]),
          ),
        ]),
      );
}

class _Count extends StatelessWidget {
  final int value;
  final String label, suffix;
  const _Count(this.value, this.label, {this.suffix = ''});
  @override
  Widget build(BuildContext context) => OnVisible(
        builder: (_, v) => Container(
          width: 160,
          padding: const EdgeInsets.symmetric(vertical: 20),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.04),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.white.withOpacity(0.08)),
          ),
          child: Column(children: [
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: v ? value.toDouble() : 0),
              duration: const Duration(milliseconds: 1600),
              curve: Curves.easeOutCubic,
              builder: (_, x, __) =>
                  GradientText('${x.round()}$suffix', style: T.display(38)),
            ),
            const SizedBox(height: 4),
            Text(label, style: T.body(12.5)),
          ]),
        ),
      );
}