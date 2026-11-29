import 'package:flutter/material.dart';
import '../core/data.dart';
import '../core/theme.dart';
import '../core/widgets.dart';

class ContactSection extends StatefulWidget {
  const ContactSection({super.key});
  @override
  State<ContactSection> createState() => _ContactSectionState();
}

class _ContactSectionState extends State<ContactSection> {
  final _name = TextEditingController();
  final _msg = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _msg.dispose();
    super.dispose();
  }

  void _send() {
    final subject = Uri.encodeComponent(
        'Portfolio enquiry from ${_name.text.trim().isEmpty ? 'a visitor' : _name.text.trim()}');
    final body = Uri.encodeComponent(_msg.text.trim());
    openUrl('mailto:$kEmail?subject=$subject&body=$body');
  }

  InputDecoration _dec(String hint) => InputDecoration(
        hintText: hint,
        hintStyle: T.body(14),
        filled: true,
        fillColor: Colors.white.withOpacity(0.05),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: C.primary)),
      );

  @override
  Widget build(BuildContext context) {
    final r = Rx.of(context);

    final info = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _Info(Icons.email_rounded, 'Email', kEmail, () => openUrl('mailto:$kEmail'), C.cyan),
      const SizedBox(height: 14),
      _Info(Icons.phone_rounded, 'Phone', kPhone, () => openUrl(kPhoneUri), C.green),
      const SizedBox(height: 14),
      _Info(Icons.location_on_rounded, 'Location', kLocation, () => openUrl(kMap), C.pink),
      const SizedBox(height: 24),
      Row(children: [
        _Social(Icons.work_rounded, 'LinkedIn', () => openUrl(kLinkedIn)),
        const SizedBox(width: 12),
        _Social(Icons.code_rounded, 'GitHub', () => openUrl(kGitHub)),
        const SizedBox(width: 12),
        _Social(Icons.chat_rounded, 'WhatsApp', () => openUrl(kWhatsApp)),
      ]),
    ]);

    final form = GlassCard(
      glow: C.primary,
      padding: const EdgeInsets.all(26),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Send a message', style: T.display(20)),
        const SizedBox(height: 18),
        TextField(controller: _name, style: T.body(14, color: C.text), decoration: _dec('Your name')),
        const SizedBox(height: 14),
        TextField(
            controller: _msg,
            maxLines: 5,
            style: T.body(14, color: C.text),
            decoration: _dec('Tell me about your project...')),
        const SizedBox(height: 18),
        GradButton(label: 'Send Message', icon: Icons.send_rounded, onTap: _send),
      ]),
    );

    return SectionWrap(
      child: Column(children: [
        const Reveal(
          child: SectionTitle(
            eyebrow: 'contact',
            title: "Let's Build",
            highlight: 'Something Great',
            center: true,
            sub: 'Have an app, AI feature or 3D game idea? I would love to hear about it.',
          ),
        ),
        const SizedBox(height: 44),
        Reveal(
          child: r.mobile
              ? Column(children: [info, const SizedBox(height: 24), form])
              : Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(child: info),
                  const SizedBox(width: 32),
                  Expanded(child: form),
                ]),
        ),
        const SizedBox(height: 70),
        Divider(color: Colors.white.withOpacity(0.08)),
        const SizedBox(height: 16),
        Text('© 2026 $kName · Designed & built with Flutter',
            textAlign: TextAlign.center, style: T.body(12.5)),
        SizedBox(height: r.mobile ? 70 : 0),
      ]),
    );
  }
}

class _Info extends StatelessWidget {
  final IconData icon;
  final String label, value;
  final VoidCallback onTap;
  final Color color;
  const _Info(this.icon, this.label, this.value, this.onTap, this.color);
  @override
  Widget build(BuildContext context) => GlassCard(
        glow: color,
        onTap: onTap,
        padding: const EdgeInsets.all(18),
        child: Row(children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
                color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(14)),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(label, style: T.body(12)),
              Text(value, style: T.body(15, color: C.text, w: FontWeight.w500)),
            ]),
          ),
          Icon(Icons.arrow_outward_rounded, size: 18, color: color),
        ]),
      );
}

class _Social extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _Social(this.icon, this.label, this.onTap);
  @override
  Widget build(BuildContext context) => Tooltip(
        message: label,
        child: GlassCard(
          onTap: onTap,
          padding: const EdgeInsets.all(14),
          radius: 16,
          child: Icon(icon, color: C.text, size: 22),
        ),
      );
}
