import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';
import '../widgets/w.dart';
import 'timer_screen.dart';

class JoinScreen extends StatefulWidget {
  const JoinScreen({super.key});
  @override
  State<JoinScreen> createState() => _JoinScreenState();
}

class _JoinScreenState extends State<JoinScreen> {
  final _ctrls = List.generate(8, (_) => TextEditingController());
  final _focus = List.generate(8, (_) => FocusNode());
  bool _loading = false;
  bool _error = false;

  String get _code => _ctrls.map((c) => c.text).join();

  void _onType(int i, String val) {
    if (val.isNotEmpty && i < 7) _focus[i + 1].requestFocus();
    if (val.isEmpty && i > 0) _focus[i - 1].requestFocus();
    setState(() { _error = false; });
  }

  void _join() async {
    if (_code.length < 8) return;
    setState(() { _loading = true; _error = false; });
    await Future.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;
    // Simulate wrong code scenario — in real app validate against backend
    setState(() { _loading = false; });
    Navigator.pushReplacement(context, pushFade(TimerScreen(
      roomName: 'Session',
      totalSeconds: 3600,
    )));
  }

  void _clearAll() {
    for (final c in _ctrls) c.clear();
    _focus[0].requestFocus();
    setState(() { _error = false; });
  }

  @override
  void dispose() {
    for (final c in _ctrls) c.dispose();
    for (final f in _focus) f.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filled = _code.length;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Join Session'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: C.border)),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

            // Header
            const Ani(child: Text('Enter your\nsession code.',
              style: TextStyle(color: C.white, fontSize: 34,
                  fontWeight: FontWeight.w900, letterSpacing: -1, height: 1.15))),
            const SizedBox(height: 8),
            const Ani(delay: Duration(milliseconds: 60),
              child: Text('Enter the 8-character code shared by your host.',
                style: TextStyle(color: C.g1, fontSize: 14, height: 1.5))),

            const SizedBox(height: 40),

            // 8-digit code boxes
            Ani(delay: const Duration(milliseconds: 100),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('SESSION CODE', style: TextStyle(color: C.g2,
                        fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 1.4)),
                    // Clear button
                    if (filled > 0)
                      GestureDetector(
                        onTap: _clearAll,
                        child: const Text('Clear', style: TextStyle(
                            color: C.g2, fontSize: 12, fontWeight: FontWeight.w600)),
                      ),
                  ],
                ),
                const SizedBox(height: 14),
                // Split into 2 groups of 4 like "ABCD EFGH"
                Row(children: [
                  // First 4
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: List.generate(4, (i) => _codeBox(i)),
                    ),
                  ),
                  // Separator dot
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Container(
                      width: 6, height: 6,
                      decoration: BoxDecoration(
                        color: filled >= 4 ? C.green : C.border,
                        shape: BoxShape.circle),
                    ),
                  ),
                  // Last 4
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: List.generate(4, (i) => _codeBox(i + 4)),
                    ),
                  ),
                ]),
              ]),
            ),

            const SizedBox(height: 12),

            // Progress indicator
            Ani(delay: const Duration(milliseconds: 140),
              child: Row(children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: filled / 8,
                      backgroundColor: C.border,
                      valueColor: AlwaysStoppedAnimation(
                          filled == 8 ? C.green : C.green.withValues(alpha: 0.5)),
                      minHeight: 3),
                  ),
                ),
                const SizedBox(width: 10),
                Text('$filled/8', style: TextStyle(
                    color: filled == 8 ? C.green : C.g2,
                    fontSize: 12, fontWeight: FontWeight.w700)),
              ]),
            ),

            if (_error) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: C.timerRed.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: C.timerRed.withValues(alpha: 0.3))),
                child: const Row(children: [
                  Icon(Icons.error_outline_rounded, color: C.timerRed, size: 16),
                  SizedBox(width: 8),
                  Text('Invalid code. Please check and try again.',
                      style: TextStyle(color: C.timerRed, fontSize: 13)),
                ]),
              ),
            ],

            const SizedBox(height: 32),

            Ani(delay: const Duration(milliseconds: 180),
              child: Btn(
                label: filled == 8 ? 'Join Session →' : 'Enter 8-digit code',
                loading: _loading,
                onTap: filled == 8 ? _join : null,
              ),
            ),

            const Spacer(),

            // Info note
            Ani(delay: const Duration(milliseconds: 220),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: C.card,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: C.border)),
                child: const Row(children: [
                  Icon(Icons.info_outline_rounded, color: C.g2, size: 18),
                  SizedBox(width: 12),
                  Expanded(child: Text(
                    'Codes are case-insensitive and expire after 24 hours. Contact your host if the code doesn\'t work.',
                    style: TextStyle(color: C.g2, fontSize: 12, height: 1.5))),
                ]),
              ),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _codeBox(int i) {
    final filled = _ctrls[i].text.isNotEmpty;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      width: 38, height: 50,
      decoration: BoxDecoration(
        color: filled ? C.green.withValues(alpha: 0.1) : C.card,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
            color: _error ? C.timerRed : (filled ? C.green : C.border),
            width: filled ? 1.5 : 1)),
      child: TextField(
        controller: _ctrls[i],
        focusNode: _focus[i],
        textAlign: TextAlign.center,
        maxLength: 1,
        textCapitalization: TextCapitalization.characters,
        inputFormatters: [FilteringTextInputFormatter.allow(RegExp('[A-Za-z0-9]'))],
        style: TextStyle(
            color: _error ? C.timerRed : C.green,
            fontSize: 18, fontWeight: FontWeight.w900),
        decoration: const InputDecoration(
          counterText: '', border: InputBorder.none,
          enabledBorder: InputBorder.none, focusedBorder: InputBorder.none,
          filled: false, contentPadding: EdgeInsets.zero),
        onChanged: (v) => _onType(i, v),
      ),
    );
  }
}