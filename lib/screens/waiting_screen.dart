import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';
import '../widgets/w.dart';
import 'timer_screen.dart';


class WaitingScreen extends StatefulWidget {
  final String roomName;
  final int duration;
  const WaitingScreen({
    super.key,
    required this.roomName,
    required this.duration,
  });
  @override
  State<WaitingScreen> createState() => _WaitingScreenState();
}

class _WaitingScreenState extends State<WaitingScreen>
    with TickerProviderStateMixin {
  late String _code;
  late AnimationController _pulse;
  late AnimationController _dotBlink;
  bool _copied = false;
  int _guests = 0;
  bool _guestApproved = false;

  @override
  void initState() {
    super.initState();
    _code = _genCode();
    _pulse = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1400))
      ..repeat(reverse: true);
    _dotBlink = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 700))
      ..repeat(reverse: true);
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) setState(() => _guests = 1);
    });
  }

  String _genCode() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ';
    final r = Random();
    final a = List.generate(4, (_) => chars[r.nextInt(chars.length)]).join();
    final b = List.generate(4, (_) => chars[r.nextInt(chars.length)]).join();
    return '$a $b';
  }

  void _copy() async {
    await Clipboard.setData(ClipboardData(text: _code.replaceAll(' ', '')));
    setState(() => _copied = true);
    await Future.delayed(const Duration(seconds: 2));
    if (mounted) setState(() => _copied = false);
  }

  void _goToTimer() {
    final route = pushFade(
      TimerScreen(
        roomName: widget.roomName,
        totalSeconds: widget.duration * 60,
      ),
    );
    Navigator.pushReplacement(context, route);
  }

  @override
  void dispose() {
    _pulse.dispose();
    _dotBlink.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 28),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Room Ready'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                  // Session info
                  Ani(
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                          color: C.card,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: C.border)),
                      child: Row(children: [
                        Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                            Text(widget.roomName,
                                style: const TextStyle(
                                    color: C.white,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 15)),
                            const SizedBox(height: 4),
                            Text('${widget.duration} min session',
                                style: const TextStyle(
                                    color: C.g1, fontSize: 13)),
                          ]),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                              color: C.timerGreen.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                  color:
                                      C.timerGreen.withValues(alpha: 0.3))),
                          child: Row(children: [
                            Dot(color: C.timerGreen, size: 7),
                            const SizedBox(width: 6),
                            const Text('Ready',
                                style: TextStyle(
                                    color: C.timerGreen,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13)),
                          ]),
                        ),
                      ]),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Code display
                  Ani(
                    delay: const Duration(milliseconds: 80),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      const Text('COPY CODE',
                          style: TextStyle(
                              color: C.g2,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.4)),
                      const SizedBox(height: 12),
                      GestureDetector(
                        onTap: _copy,
                        child: ScaleTransition(
                          scale: Tween<double>(begin: 0.98, end: 1.02)
                              .animate(CurvedAnimation(
                                  parent: _pulse,
                                  curve: Curves.easeInOut)),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                                vertical: 28, horizontal: 20),
                            decoration: BoxDecoration(
                                color: C.green.withValues(alpha: 0.07),
                                borderRadius: BorderRadius.circular(20),
                                border:
                                    Border.all(color: C.green, width: 1.5)),
                            child: Column(children: [
                              Text(_code,
                                  style: const TextStyle(
                                      color: C.green,
                                      fontSize: 38,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 6)),
                              const SizedBox(height: 14),
                              AnimatedSwitcher(
                                duration: const Duration(milliseconds: 200),
                                child: Row(
                                  key: ValueKey(_copied),
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                        _copied
                                            ? Icons.check_circle_rounded
                                            : Icons.copy_rounded,
                                        color: C.green,
                                        size: 16),
                                    const SizedBox(width: 6),
                                    Text(
                                        _copied
                                            ? 'Copied!'
                                            : 'Tap to copy',
                                        style: const TextStyle(
                                            color: C.green,
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600)),
                                  ],
                                ),
                              ),
                            ]),
                          ),
                        ),
                      ),
                    ]),
                  ),

                  const SizedBox(height: 20),

                  // Guest status
                  Ani(
                    delay: const Duration(milliseconds: 160),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 400),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                          color: _guests > 0
                              ? (_guestApproved
                                  ? C.timerGreen.withValues(alpha: 0.1)
                                  : C.timerYellow.withValues(alpha: 0.08))
                              : C.card,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                              color: _guests > 0
                                  ? (_guestApproved
                                      ? C.timerGreen
                                      : C.timerYellow)
                                  : C.border)),
                      child: Row(children: [
                        AnimatedBuilder(
                          animation: _dotBlink,
                          builder: (context2, child2) => Opacity(
                            opacity: _guests > 0
                                ? 0.5 + _dotBlink.value * 0.5
                                : 1.0,
                            child: Dot(
                                color: _guests > 0
                                    ? (_guestApproved
                                        ? C.timerGreen
                                        : C.timerYellow)
                                    : C.g2),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: AnimatedSwitcher(
                            duration: const Duration(milliseconds: 300),
                            child: Text(
                              key: ValueKey('$_guests$_guestApproved'),
                              _guests == 0
                                  ? 'Waiting for guest...'
                                  : _guestApproved
                                      ? 'Guest approved — ready to start!'
                                      : '1 guest waiting for approval',
                              style: TextStyle(
                                  color: _guests == 0
                                      ? C.g1
                                      : _guestApproved
                                          ? C.timerGreen
                                          : C.white,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14),
                            ),
                          ),
                        ),
                        if (_guests > 0 && !_guestApproved)
                          GestureDetector(
                            onTap: () =>
                                setState(() => _guestApproved = true),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 8),
                              decoration: BoxDecoration(
                                  color: C.green,
                                  borderRadius: BorderRadius.circular(10)),
                              child: const Text('Admit',
                                  style: TextStyle(
                                      color: C.black,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 13)),
                            ),
                          ),
                        if (_guestApproved)
                          const Icon(Icons.check_circle_rounded,
                              color: C.timerGreen, size: 22),
                      ]),
                    ),
                  ),

                  const SizedBox(height: 16),

                  Ani(
                    delay: const Duration(milliseconds: 200),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                          color: C.card,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: C.border)),
                      child: const Row(children: [
                        Icon(Icons.info_outline_rounded,
                            color: C.g2, size: 16),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Share the code with your guest. Tap the button below to start.',
                            style: TextStyle(
                                color: C.g2, fontSize: 12, height: 1.5),
                          ),
                        ),
                      ]),
                    ),
                  ),
                ]),
              ),
            ),

            const SizedBox(height: 16),

            Ani(
              delay: const Duration(milliseconds: 250),
              child: Btn(
                label: 'Summarize & Start Timer',
                icon: Icons.play_arrow_rounded,
                onTap: _goToTimer,
              ),
            ),
            const SizedBox(height: 10),
            Ani(
              delay: const Duration(milliseconds: 280),
              child: OutBtn(
                label: 'Cancel Room',
                borderColor: C.timerRed.withValues(alpha: 0.4),
                labelColor: C.timerRed,
                onTap: () =>
                    Navigator.popUntil(context, (r) => r.isFirst),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}