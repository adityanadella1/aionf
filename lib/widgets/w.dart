import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

// ── Route helpers ─────────────────────────────────────────────────────────────
Route pushRight(Widget p) => PageRouteBuilder(
  pageBuilder: (_, a, __) => p,
  transitionsBuilder: (_, a, __, child) => SlideTransition(
    position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
        .animate(CurvedAnimation(parent: a, curve: Curves.easeOutCubic)),
    child: child),
  transitionDuration: const Duration(milliseconds: 360),
);

Route pushUp(Widget p) => PageRouteBuilder(
  pageBuilder: (_, a, __) => p,
  transitionsBuilder: (_, a, __, child) => SlideTransition(
    position: Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero)
        .animate(CurvedAnimation(parent: a, curve: Curves.easeOutCubic)),
    child: child),
  transitionDuration: const Duration(milliseconds: 400),
);

Route pushFade(Widget p) => PageRouteBuilder(
  pageBuilder: (_, a, __) => p,
  transitionsBuilder: (_, a, __, child) =>
      FadeTransition(opacity: CurvedAnimation(parent: a, curve: Curves.easeOut), child: child),
  transitionDuration: const Duration(milliseconds: 300),
);

// ── Animate-in wrapper ────────────────────────────────────────────────────────
class Ani extends StatefulWidget {
  final Widget child;
  final Duration delay;
  final double dy;
  const Ani({super.key, required this.child, this.delay = Duration.zero, this.dy = 20});
  @override
  State<Ani> createState() => _AniState();
}
class _AniState extends State<Ani> with SingleTickerProviderStateMixin {
  late AnimationController _c;
  late Animation<double> _op;
  late Animation<Offset> _sl;
  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 450));
    _op = CurvedAnimation(parent: _c, curve: Curves.easeOut);
    _sl = Tween<Offset>(begin: Offset(0, widget.dy / 500), end: Offset.zero)
        .animate(CurvedAnimation(parent: _c, curve: Curves.easeOutCubic));
    Future.delayed(widget.delay, () { if (mounted) _c.forward(); });
  }
  @override
  void dispose() { _c.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) =>
      FadeTransition(opacity: _op, child: SlideTransition(position: _sl, child: widget.child));
}

// ── Primary button ────────────────────────────────────────────────────────────
class Btn extends StatefulWidget {
  final String label;
  final VoidCallback? onTap;
  final bool loading;
  final IconData? icon;
  final Color? color;
  final Color? textColor;
  const Btn({super.key, required this.label, this.onTap, this.loading = false,
      this.icon, this.color, this.textColor});
  @override
  State<Btn> createState() => _BtnState();
}
class _BtnState extends State<Btn> with SingleTickerProviderStateMixin {
  late AnimationController _c;
  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 90),
        lowerBound: 0.95, upperBound: 1.0)..value = 1.0;
  }
  @override
  void dispose() { _c.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    final bg = widget.color ?? C.green;
    final fg = widget.textColor ?? C.black;
    final enabled = widget.onTap != null && !widget.loading;
    return GestureDetector(
      onTapDown: enabled ? (_) => _c.reverse() : null,
      onTapUp: enabled ? (_) { _c.forward(); widget.onTap!(); } : null,
      onTapCancel: () => _c.forward(),
      child: ScaleTransition(
        scale: _c,
        child: Container(
          width: double.infinity, height: 56,
          decoration: BoxDecoration(
            color: enabled ? bg : bg.withValues(alpha: 0.35),
            borderRadius: BorderRadius.circular(14),
            boxShadow: enabled ? [BoxShadow(color: bg.withValues(alpha: 0.22),
                blurRadius: 18, offset: const Offset(0, 5))] : []),
          child: Center(child: widget.loading
            ? SizedBox(width: 20, height: 20,
                child: CircularProgressIndicator(strokeWidth: 2.5, color: fg))
            : Row(mainAxisSize: MainAxisSize.min, children: [
                if (widget.icon != null) ...[
                  Icon(widget.icon, color: fg, size: 18),
                  const SizedBox(width: 8)],
                Text(widget.label, style: TextStyle(color: fg,
                    fontWeight: FontWeight.w800, fontSize: 15, letterSpacing: 0.2)),
              ])),
        ),
      ),
    );
  }
}

// ── Ghost button ──────────────────────────────────────────────────────────────
class OutBtn extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final Color? borderColor;
  final Color? labelColor;
  final Widget? leading;
  const OutBtn({super.key, required this.label, this.onTap,
      this.borderColor, this.labelColor, this.leading});
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      width: double.infinity, height: 56,
      decoration: BoxDecoration(
        color: C.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor ?? C.borderLit, width: 1.5)),
      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        if (leading != null) ...[leading!, const SizedBox(width: 10)],
        Text(label, style: TextStyle(color: labelColor ?? C.white,
            fontWeight: FontWeight.w700, fontSize: 15)),
      ]),
    ),
  );
}

// ── Labelled input ────────────────────────────────────────────────────────────
class LabelInput extends StatelessWidget {
  final String label;
  final String? hint;
  final TextEditingController? controller;
  final bool obscure;
  final TextInputType? type;
  final Widget? suffix;
  final Widget? prefix;
  final ValueChanged<String>? onChange;
  final int? maxLines;
  const LabelInput({super.key, required this.label, this.hint,
      this.controller, this.obscure = false, this.type,
      this.suffix, this.prefix, this.onChange, this.maxLines = 1});
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: const TextStyle(color: C.g1, fontSize: 12,
          fontWeight: FontWeight.w600, letterSpacing: 0.3)),
      const SizedBox(height: 8),
      TextField(
        controller: controller, obscureText: obscure,
        keyboardType: type, onChanged: onChange, maxLines: maxLines,
        style: const TextStyle(color: C.white, fontSize: 15, fontWeight: FontWeight.w500),
        decoration: InputDecoration(hintText: hint, suffixIcon: suffix, prefixIcon: prefix)),
    ]);
}

// ── Glowing dot ───────────────────────────────────────────────────────────────
class Dot extends StatelessWidget {
  final Color color;
  final double size;
  const Dot({super.key, required this.color, this.size = 8});
  @override
  Widget build(BuildContext context) => Container(
    width: size, height: size,
    decoration: BoxDecoration(
      color: color, shape: BoxShape.circle,
      boxShadow: [BoxShadow(color: color.withValues(alpha: 0.55), blurRadius: 8)]),
  );
}

// ── Section label ─────────────────────────────────────────────────────────────
class SecLabel extends StatelessWidget {
  final String text;
  final String? action;
  final VoidCallback? onAction;
  const SecLabel(this.text, {super.key, this.action, this.onAction});
  @override
  Widget build(BuildContext context) => Row(children: [
    Text(text.toUpperCase(), style: const TextStyle(color: C.g2, fontSize: 11,
        fontWeight: FontWeight.w700, letterSpacing: 1.4)),
    const Spacer(),
    if (action != null) GestureDetector(
      onTap: onAction,
      child: Text(action!, style: const TextStyle(color: C.green,
          fontSize: 12, fontWeight: FontWeight.w600))),
  ]);
}

// ── Room card — NO price ──────────────────────────────────────────────────────
class RoomCard extends StatelessWidget {
  final String name;
  final String sub;
  final String duration;
  final String spots;
  final Color accent;
  final bool live;
  final VoidCallback? onTap;
  const RoomCard({super.key, required this.name, required this.sub,
      required this.duration, required this.spots,
      this.accent = C.green, this.live = false, this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: C.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: live ? accent.withValues(alpha: 0.4) : C.border)),
      child: Column(children: [
        Container(
          height: 2,
          decoration: BoxDecoration(
            color: accent,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            boxShadow: [BoxShadow(color: accent.withValues(alpha: 0.35), blurRadius: 8)])),
        Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              if (live) ...[
                Dot(color: accent), const SizedBox(width: 6),
                Text('LIVE', style: TextStyle(color: accent, fontSize: 10,
                    fontWeight: FontWeight.w800, letterSpacing: 1.2)),
                const SizedBox(width: 8)],
              Expanded(child: Text(name, style: const TextStyle(color: C.white,
                  fontWeight: FontWeight.w700, fontSize: 15),
                  maxLines: 1, overflow: TextOverflow.ellipsis)),
            ]),
            const SizedBox(height: 4),
            Text(sub, style: const TextStyle(color: C.g1, fontSize: 13)),
            const SizedBox(height: 10),
            Row(children: [
              _pill(Icons.schedule_outlined, duration),
              const SizedBox(width: 10),
              _pill(Icons.group_outlined, '$spots spots'),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: accent.withValues(alpha: 0.3))),
                child: Text('Join →', style: TextStyle(color: accent,
                    fontSize: 12, fontWeight: FontWeight.w700))),
            ]),
          ]),
        ),
      ]),
    ),
  );

  Widget _pill(IconData ic, String t) => Row(children: [
    Icon(ic, color: C.g2, size: 13),
    const SizedBox(width: 4),
    Text(t, style: const TextStyle(color: C.g2, fontSize: 12)),
  ]);
}

// ── Stat box — no price ───────────────────────────────────────────────────────
class StatBox extends StatelessWidget {
  final String val;
  final String lbl;
  final Color? valColor;
  const StatBox({super.key, required this.val, required this.lbl, this.valColor});
  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
      decoration: BoxDecoration(color: C.card, borderRadius: BorderRadius.circular(14),
          border: Border.all(color: C.border)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(val, style: TextStyle(color: valColor ?? C.white,
            fontSize: 20, fontWeight: FontWeight.w900)),
        const SizedBox(height: 2),
        Text(lbl, style: const TextStyle(color: C.g2, fontSize: 11)),
      ]),
    ),
  );
}