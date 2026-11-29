import 'package:flutter/material.dart';
import '../core/data.dart';
import '../core/theme.dart';
import '../core/widgets.dart';

class ProjectsSection extends StatefulWidget {
  const ProjectsSection({super.key});
  @override
  State<ProjectsSection> createState() => _ProjectsSectionState();
}

class _ProjectsSectionState extends State<ProjectsSection> {
  static const _cats = ['All', '3D Game', 'Professional', 'Open Source', 'Mini Projects', 'AI'];
  String _cat = 'All';

  List<Project> get _list {
    if (_cat == 'All') return kProjects;
    if (_cat == 'AI') return kProjects.where((p) => p.isAI).toList();
    return kProjects.where((p) => p.type == _cat).toList();
  }

  @override
  Widget build(BuildContext context) {
    return SectionWrap(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Reveal(
          child: SectionTitle(
            eyebrow: 'projects',
            title: 'Featured',
            highlight: 'Work',
            sub: 'Live apps, open-source packages and experiments. Tap any card for details.',
          ),
        ),
        const SizedBox(height: 32),
        Wrap(spacing: 10, runSpacing: 10, children: [
          for (final c in _cats)
            MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                onTap: () => setState(() => _cat = c),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                  decoration: BoxDecoration(
                    gradient: c == _cat ? C.grad : null,
                    color: c == _cat ? null : Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(
                        color: c == _cat ? Colors.transparent : Colors.white.withOpacity(0.12)),
                  ),
                  child: Text(c,
                      style: T.body(13.5,
                          color: c == _cat ? Colors.white : C.muted,
                          w: FontWeight.w600,
                          h: 1.2)),
                ),
              ),
            ),
        ]),
        const SizedBox(height: 28),
        LayoutBuilder(builder: (_, c) {
          final cols = c.maxWidth > 980 ? 3 : (c.maxWidth > 640 ? 2 : 1);
          final cw = (c.maxWidth - 20 * (cols - 1)) / cols;
          final list = _list;
          return AnimatedSwitcher(
            duration: const Duration(milliseconds: 350),
            child: Wrap(
              key: ValueKey(_cat),
              spacing: 20,
              runSpacing: 20,
              children: [
                for (var i = 0; i < list.length; i++)
                  SizedBox(
                    width: cw,
                    child: Reveal(delayMs: (i % 3) * 90, child: _Card(list[i])),
                  ),
              ],
            ),
          );
        }),
      ]),
    );
  }
}

class _Card extends StatelessWidget {
  final Project p;
  const _Card(this.p);
  @override
  Widget build(BuildContext context) => GlassCard(
        glow: p.color,
        onTap: () => _detail(context, p),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                  color: p.color.withOpacity(0.18),
                  borderRadius: BorderRadius.circular(14)),
              child: Icon(p.icon, color: p.color, size: 26),
            ),
            Pill(p.type, color: p.color),
          ]),
          const SizedBox(height: 18),
          Text(p.title, style: T.display(20), maxLines: 1, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 4),
          Text(p.platform, style: T.mono(11.5, color: p.color)),
          const SizedBox(height: 10),
          Text(p.desc, style: T.body(13.5), maxLines: 3, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 16),
          Wrap(spacing: 6, runSpacing: 6, children: [
            for (final t in p.tech.take(4)) Pill(t, color: C.muted),
          ]),
          const SizedBox(height: 18),
          Row(children: [
            if (p.rating > 0) ...[
              const Icon(Icons.star_rounded, size: 16, color: Color(0xFFFFC857)),
              const SizedBox(width: 4),
              Text(p.rating.toStringAsFixed(1), style: T.body(12.5, color: C.text)),
            ],
            if (p.downloads != 'N/A') ...[
              const SizedBox(width: 14),
              const Icon(Icons.download_rounded, size: 15, color: C.muted),
              const SizedBox(width: 4),
              Text(p.downloads, style: T.body(12.5)),
            ],
            const Spacer(),
            Text('Details', style: T.body(12.5, color: p.color, w: FontWeight.w600)),
            Icon(Icons.arrow_forward_rounded, size: 16, color: p.color),
          ]),
        ]),
      );
}

void _detail(BuildContext context, Project p) {
  showDialog(
    context: context,
    barrierColor: Colors.black.withOpacity(0.75),
    builder: (_) => Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Container(
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: C.card,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: p.color.withOpacity(0.5)),
            boxShadow: [BoxShadow(color: p.color.withOpacity(0.3), blurRadius: 50)],
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Icon(p.icon, color: p.color, size: 30),
                  const SizedBox(width: 12),
                  Expanded(child: Text(p.title, style: T.display(24))),
                  IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close_rounded, color: C.muted)),
                ]),
                const SizedBox(height: 12),
                Text(p.desc, style: T.body(14.5)),
                const SizedBox(height: 20),
                Text('Key features', style: T.display(15)),
                const SizedBox(height: 10),
                for (final f in p.features)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Icon(Icons.check_circle_rounded, size: 17, color: p.color),
                      const SizedBox(width: 10),
                      Expanded(child: Text(f, style: T.body(13.5, color: C.text))),
                    ]),
                  ),
                const SizedBox(height: 14),
                Wrap(spacing: 6, runSpacing: 6, children: [
                  for (final t in p.tech) Pill(t, color: p.color),
                ]),
                const SizedBox(height: 24),
                Wrap(spacing: 12, runSpacing: 12, children: [
                  GradButton(
                      label: p.platform == 'GitHub' || p.platform == 'Web App'
                          ? 'Source Code'
                          : 'Open on ${p.platform}',
                      icon: Icons.open_in_new_rounded,
                      onTap: () => openUrl(p.url)),
                  if (p.liveUrl != null)
                    GradButton(
                        label: 'Live Demo',
                        icon: Icons.play_arrow_rounded,
                        filled: false,
                        onTap: () => openUrl(p.liveUrl!)),
                ]),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}