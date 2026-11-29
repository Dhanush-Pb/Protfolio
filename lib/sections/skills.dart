import 'package:flutter/material.dart';
import '../core/data.dart';
import '../core/scenes3d.dart';
import '../core/theme.dart';
import '../core/widgets.dart';

class SkillsSection extends StatefulWidget {
  const SkillsSection({super.key});
  @override
  State<SkillsSection> createState() => _SkillsSectionState();
}

class _SkillsSectionState extends State<SkillsSection> {
  int _tab = 0; // start on Mobile & Full-Stack

  @override
  Widget build(BuildContext context) {
    final r = Rx.of(context);
    final w = MediaQuery.sizeOf(context).width;
    final sphere = Center(
      child: SkillSphere(
          items: kSphereTags,
          size: r.mobile ? w - 40 : (r.tablet ? 420 : 500)),
    );
    final g = kSkillGroups[_tab];

    final panel = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Wrap(spacing: 10, runSpacing: 10, children: [
        for (var i = 0; i < kSkillGroups.length; i++)
          _Tab(kSkillGroups[i], i == _tab, () => setState(() => _tab = i)),
      ]),
      const SizedBox(height: 20),
      AnimatedSwitcher(
        duration: const Duration(milliseconds: 350),
        child: GlassCard(
          key: ValueKey(_tab),
          glow: g.color,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(g.blurb, style: T.body(14.5)),
            const SizedBox(height: 22),
            for (final s in g.skills) _Bar(s, g.color),
          ]),
        ),
      ),
    ]);

    return SectionWrap(
      child: Column(children: [
        const Reveal(
          child: SectionTitle(
            eyebrow: 'skills',
            title: 'Tech',
            highlight: 'Arsenal',
            center: true,
            sub: 'From pixel-perfect mobile apps to AI features and real-time 3D. '
                'Drag the sphere to explore.',
          ),
        ),
        const SizedBox(height: 40),
        r.mobile
            ? Column(children: [sphere, const SizedBox(height: 24), panel])
            : Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                Expanded(child: sphere),
                const SizedBox(width: 40),
                Expanded(child: panel),
              ]),
        const SizedBox(height: 64),
        Reveal(
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text('What I specialise in', style: T.display(24)),
          ),
        ),
        const SizedBox(height: 20),
        LayoutBuilder(builder: (_, c) {
          final cols = c.maxWidth > 1000 ? 4 : (c.maxWidth > 600 ? 2 : 1);
          final cw = (c.maxWidth - 18 * (cols - 1)) / cols;
          return Wrap(spacing: 18, runSpacing: 18, children: [
            for (var i = 0; i < kBuilding.length; i++)
              SizedBox(
                width: cw,
                child: Reveal(
                    delayMs: i * 100, child: _BuildCard(kBuilding[i])),
              ),
          ]);
        }),
      ]),
    );
  }
}

class _Tab extends StatelessWidget {
  final SkillGroup g;
  final bool active;
  final VoidCallback onTap;
  const _Tab(this.g, this.active, this.onTap);
  @override
  Widget build(BuildContext context) => MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: active ? g.color.withOpacity(0.18) : Colors.white.withOpacity(0.04),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(
                  color: active ? g.color : Colors.white.withOpacity(0.1)),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(g.icon, size: 16, color: active ? g.color : C.muted),
              const SizedBox(width: 8),
              Text(g.name,
                  style: T.body(13,
                      color: active ? C.text : C.muted,
                      w: FontWeight.w600,
                      h: 1.2)),
            ]),
          ),
        ),
      );
}

class _Bar extends StatelessWidget {
  final Skill s;
  final Color color;
  const _Bar(this.s, this.color);
  String get _lvl => s.level >= .92 ? 'Expert' : (s.level >= .85 ? 'Advanced' : 'Proficient');
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: OnVisible(
          builder: (_, v) => Column(children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Flexible(
                  child: Text(s.name,
                      style: T.body(13.5, color: C.text, w: FontWeight.w500))),
              Text(_lvl, style: T.mono(11.5, color: color)),
            ]),
            const SizedBox(height: 8),
            LayoutBuilder(
              builder: (_, c) => Stack(children: [
                Container(
                  height: 7,
                  decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(6)),
                ),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 1100),
                  curve: Curves.easeOutCubic,
                  height: 7,
                  width: v ? c.maxWidth * s.level : 0,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [color, color.withOpacity(0.5)]),
                    borderRadius: BorderRadius.circular(6),
                    boxShadow: [BoxShadow(color: color.withOpacity(0.5), blurRadius: 8)],
                  ),
                ),
              ]),
            ),
          ]),
        ),
      );
}

class _BuildCard extends StatelessWidget {
  final Building b;
  const _BuildCard(this.b);
  @override
  Widget build(BuildContext context) => GlassCard(
        glow: b.color,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Icon(b.icon, color: b.color, size: 30),
            Pill('EXPERTISE', color: b.color),
          ]),
          const SizedBox(height: 16),
          Text(b.title, style: T.display(19)),
          const SizedBox(height: 6),
          Text(b.desc, style: T.body(13.5)),
        ]),
      );
}