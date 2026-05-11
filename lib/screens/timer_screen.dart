import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';
// w.dart intentionally not imported to avoid circular dependency

// ── Persistent counter (in-memory, survives navigation) ──────────────────────
class _Counter {
  static int value = 0;
  static void increment() => value++;
  static void reset() => value = 0;
}

class TimerScreen extends StatefulWidget {
  final String roomName;
  final int totalSeconds;
  const TimerScreen({
    super.key,
    required this.roomName,
    required this.totalSeconds,
  });
  @override
  State<TimerScreen> createState() => _TimerScreenState();
}

class _TimerScreenState extends State<TimerScreen>
    with TickerProviderStateMixin {

  // ── Timer state ────────────────────────────────────────────────────────────
  late int _totalSecs;
  late int _left;
  Timer? _timer;
  bool _paused = false;
  bool _ended = false;
  bool _autoRestart = false;

  // ── GYOR thresholds (user-configurable) ────────────────────────────────────
  int _yellowAt = 300;   // 5 min
  int _orangeAt = 120;   // 2 min

  // ── Mode: countdown vs target time ────────────────────────────────────────
  bool _targetMode = false;
  TimeOfDay _targetTime = TimeOfDay.now();

  // ── Animations ────────────────────────────────────────────────────────────
  late AnimationController _flash;
  late AnimationController _scalePulse;
  late Animation<double> _scaleAnim;
  late AnimationController _counterPop;
  late Animation<double> _counterScale;

  @override
  void initState() {
    super.initState();
    _totalSecs = widget.totalSeconds;
    _left = _totalSecs;

    _flash = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 500))
      ..repeat(reverse: true);

    _scalePulse = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900))
      ..repeat(reverse: true);
    _scaleAnim = Tween<double>(begin: 0.96, end: 1.04)
        .animate(CurvedAnimation(parent: _scalePulse, curve: Curves.easeInOut));

    _counterPop = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 400));
    _counterScale = TweenSequence([
      TweenSequenceItem(tween: Tween<double>(begin: 1, end: 1.4), weight: 50),
      TweenSequenceItem(tween: Tween<double>(begin: 1.4, end: 1), weight: 50),
    ]).animate(CurvedAnimation(parent: _counterPop, curve: Curves.elasticOut));

    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_paused || !mounted) return;
      setState(() {
        if (_left > 0) {
          _left--;
        } else {
          _onExpired();
        }
      });
    });
  }

  void _onExpired() {
    _timer?.cancel();
    // ── Auto-counter increments at 00:00 ────────────────────────────────────
    _Counter.increment();
    _counterPop.forward(from: 0);

    if (_autoRestart) {
      // ── Recursive auto-restart ───────────────────────────────────────────
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) {
          setState(() {
            _left = _totalSecs;
            _ended = false;
          });
          _startTimer();
        }
      });
    } else {
      setState(() => _ended = true);
    }
  }

  // ── GYOR logic ─────────────────────────────────────────────────────────────
  Color get _bgColor {
    if (_ended || _left == 0) return C.timerRed;
    if (_left <= _orangeAt) return C.timerOrange;
    if (_left <= _yellowAt) return C.timerYellow;
    return C.timerGreen;
  }

  Color get _fgColor {
    // Yellow phase → dark text; all others → white
    if (_left <= _yellowAt && _left > _orangeAt) return Colors.black;
    return Colors.white;
  }

  String get _phase {
    if (_ended || _left == 0) return 'EXPIRED';
    if (_left <= _orangeAt) return 'URGENCY';
    if (_left <= _yellowAt) return 'WARNING';
    return 'IN SESSION';
  }

  bool get _isRed => _ended || _left == 0;
  bool get _isOrange => !_isRed && _left <= _orangeAt;
  bool get _isYellow => !_isRed && !_isOrange && _left <= _yellowAt;

  String _fmt(int s) {
    final h = s ~/ 3600;
    final m = (s % 3600) ~/ 60;
    final sec = s % 60;
    if (h > 0) {
      return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:${sec.toString().padLeft(2, '0')}';
    }
    return '${m.toString().padLeft(2, '0')}:${sec.toString().padLeft(2, '0')}';
  }

  double get _progress => _totalSecs > 0 ? _left / _totalSecs : 0;

  // ── Target time mode: recalculate delta ────────────────────────────────────
  void _applyTargetTime(TimeOfDay t) {
    final now = DateTime.now();
    var target = DateTime(now.year, now.month, now.day, t.hour, t.minute);
    if (target.isBefore(now)) target = target.add(const Duration(days: 1));
    final delta = target.difference(now).inSeconds;
    setState(() {
      _targetTime = t;
      _totalSecs = delta;
      _left = delta;
      _ended = false;
    });
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _flash.dispose();
    _scalePulse.dispose();
    _counterPop.dispose();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 600),
      color: _bgColor,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Column(children: [

            // ── Top bar ────────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              child: Row(children: [
                Text('AION', style: TextStyle(
                    color: _fgColor.withOpacity(0.5), fontSize: 14,
                    fontWeight: FontWeight.w900, letterSpacing: 3)),
                const Spacer(),
                // Phase badge
                AnimatedContainer(
                  duration: const Duration(milliseconds: 400),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _fgColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20)),
                  child: Text(_phase, style: TextStyle(color: _fgColor,
                      fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.5)),
                ),
                const SizedBox(width: 10),
                // Settings
                GestureDetector(
                  onTap: () => _showSettings(context),
                  child: Container(
                    width: 36, height: 36,
                    decoration: BoxDecoration(
                      color: _fgColor.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(10)),
                    child: Icon(Icons.tune_rounded, color: _fgColor, size: 18),
                  ),
                ),
              ]),
            ),

            const Spacer(),

            // ── Auto-counter display ───────────────────────────────────────
            ScaleTransition(
              scale: _counterScale,
              child: GestureDetector(
                onLongPress: _showEndDayDialog,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                  decoration: BoxDecoration(
                    color: _fgColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(16)),
                  child: Column(children: [
                    Text('${_Counter.value}', style: TextStyle(
                        color: _fgColor, fontSize: 36,
                        fontWeight: FontWeight.w900, letterSpacing: -1)),
                    Text('SESSIONS', style: TextStyle(
                        color: _fgColor.withOpacity(0.6), fontSize: 10,
                        fontWeight: FontWeight.w700, letterSpacing: 1.5)),
                  ]),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // ── Big timer ──────────────────────────────────────────────────
            ScaleTransition(
              scale: (_isRed || _isOrange)
                  ? _scaleAnim
                  : const AlwaysStoppedAnimation(1.0),
              child: AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 400),
                style: TextStyle(
                  color: _fgColor,
                  fontSize: _isRed ? 100 : 88,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -4,
                  height: 1,
                ),
                child: AnimatedBuilder(
                  animation: _flash,
                  builder: (_, child) => Opacity(
                    opacity: _isRed && !_ended
                        ? 0.4 + _flash.value * 0.6
                        : 1.0,
                    child: child,
                  ),
                  child: Text(_fmt(_left)),
                ),
              ),
            ),

            const SizedBox(height: 8),

            Text(widget.roomName, style: TextStyle(
                color: _fgColor.withOpacity(0.5),
                fontSize: 15, fontWeight: FontWeight.w600)),

            const SizedBox(height: 24),

            // ── Progress bar ───────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Column(children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: _progress,
                    backgroundColor: _fgColor.withOpacity(0.2),
                    valueColor: AlwaysStoppedAnimation(_fgColor),
                    minHeight: 5),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(_fmt(_totalSecs - _left) + ' elapsed',
                        style: TextStyle(
                            color: _fgColor.withOpacity(0.4), fontSize: 11)),
                    Text(_fmt(_left) + ' left',
                        style: TextStyle(
                            color: _fgColor.withOpacity(0.7), fontSize: 11,
                            fontWeight: FontWeight.w700)),
                  ],
                ),
              ]),
            ),

            const Spacer(),

            // ── Warning banners ────────────────────────────────────────────
            if (_isYellow || _isOrange || _isRed) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: AnimatedBuilder(
                  animation: _flash,
                  builder: (_, child) => Opacity(
                    opacity: _isRed
                        ? 0.4 + _flash.value * 0.6
                        : 1.0,
                    child: child,
                  ),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        vertical: 12, horizontal: 18),
                    decoration: BoxDecoration(
                      color: _fgColor.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(14)),
                    child: Text(
                      _isRed
                          ? _ended
                              ? '✅  Session complete — counter updated!'
                              : '🔴  Time is up!'
                          : _isOrange
                              ? '🟠  Urgency — ${_fmt(_left)} remaining'
                              : '🟡  Warning — ${_fmt(_left)} remaining',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: _fgColor,
                          fontWeight: FontWeight.w700, fontSize: 14),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],

            // ── Auto-restart toggle ────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(children: [
                Icon(Icons.loop_rounded,
                    color: _fgColor.withOpacity(0.7), size: 18),
                const SizedBox(width: 8),
                Text('Auto-Restart', style: TextStyle(
                    color: _fgColor.withOpacity(0.7),
                    fontWeight: FontWeight.w600, fontSize: 14)),
                const Spacer(),
                Switch(
                  value: _autoRestart,
                  onChanged: (v) => setState(() => _autoRestart = v),
                  activeColor: _fgColor,
                  activeTrackColor: _fgColor.withOpacity(0.3),
                  inactiveThumbColor: _fgColor.withOpacity(0.4),
                  inactiveTrackColor: _fgColor.withOpacity(0.15),
                ),
              ]),
            ),

            const SizedBox(height: 12),

            // ── Controls ───────────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
              child: Row(children: [
                // Pause/Resume
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      if (_ended) {
                        // Restart manually
                        setState(() {
                          _left = _totalSecs;
                          _ended = false;
                        });
                        _startTimer();
                      } else {
                        setState(() => _paused = !_paused);
                      }
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      height: 54,
                      decoration: BoxDecoration(
                        color: _fgColor.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(14)),
                      child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                        Icon(
                          _ended
                              ? Icons.replay_rounded
                              : _paused
                                  ? Icons.play_arrow_rounded
                                  : Icons.pause_rounded,
                          color: _fgColor, size: 24),
                        const SizedBox(width: 8),
                        Text(
                          _ended
                              ? 'Restart'
                              : _paused ? 'Resume' : 'Pause',
                          style: TextStyle(color: _fgColor,
                              fontWeight: FontWeight.w700, fontSize: 15)),
                      ]),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                // Stop
                GestureDetector(
                  onTap: () => _showEndDialog(context),
                  child: Container(
                    width: 54, height: 54,
                    decoration: BoxDecoration(
                      color: _fgColor.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(14)),
                    child: Icon(Icons.stop_rounded, color: _fgColor, size: 26),
                  ),
                ),
              ]),
            ),
          ]),
        ),
      ),
    );
  }

  // ── Settings sheet: thresholds + mode switch ───────────────────────────────
  void _showSettings(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: C.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.65,
          maxChildSize: 0.92,
          minChildSize: 0.4,
          builder: (_, sc) => SingleChildScrollView(
            controller: sc,
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
                width: 36, height: 4,
                margin: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                    color: C.g2, borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 8),

            const Align(alignment: Alignment.centerLeft,
              child: Text('Timer Settings', style: TextStyle(color: C.white,
                  fontSize: 18, fontWeight: FontWeight.w800))),
            const SizedBox(height: 20),

            // Mode toggle
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                  color: C.card, borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: C.border)),
              child: Row(children: [
                _modeTab('Countdown', !_targetMode, () {
                  setState(() => _targetMode = false);
                  setS(() {});
                }),
                _modeTab('Target Time', _targetMode, () {
                  setState(() => _targetMode = true);
                  setS(() {});
                }),
              ]),
            ),
            const SizedBox(height: 20),

            if (_targetMode) ...[
              // Target time picker
              GestureDetector(
                onTap: () async {
                  final t = await showTimePicker(
                    context: ctx,
                    initialTime: _targetTime,
                    builder: (c, child) => Theme(
                      data: ThemeData.dark().copyWith(
                        colorScheme: const ColorScheme.dark(
                            primary: C.green, surface: C.card)),
                      child: child!));
                  if (t != null) {
                    _applyTargetTime(t);
                    setS(() {});
                    Navigator.pop(ctx);
                  }
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: C.card, borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: C.green.withOpacity(0.4))),
                  child: Row(children: [
                    const Icon(Icons.access_time_rounded,
                        color: C.green, size: 22),
                    const SizedBox(width: 14),
                    Column(crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      const Text('Target Time', style: TextStyle(
                          color: C.g1, fontSize: 12, fontWeight: FontWeight.w600)),
                      Text('${_targetTime.hourOfPeriod}:${_targetTime.minute.toString().padLeft(2, '0')} ${_targetTime.period.name.toUpperCase()}',
                          style: const TextStyle(color: C.white,
                              fontSize: 22, fontWeight: FontWeight.w800)),
                    ]),
                    const Spacer(),
                    const Icon(Icons.edit_rounded, color: C.g2, size: 18),
                  ]),
                ),
              ),
            ] else ...[
              // GYOR thresholds
              _threshold(
                color: C.timerYellow,
                label: 'Yellow Warning',
                value: _yellowAt,
                min: 60, max: 600,
                onChanged: (v) {
                  setState(() => _yellowAt = v);
                  setS(() {});
                },
              ),
              const SizedBox(height: 12),
              _threshold(
                color: C.timerOrange,
                label: 'Orange Urgency',
                value: _orangeAt,
                min: 30, max: 300,
                onChanged: (v) {
                  setState(() => _orangeAt = v);
                  setS(() {});
                },
              ),
            ],

            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(ctx),
                style: ElevatedButton.styleFrom(
                  backgroundColor: C.green,
                  foregroundColor: C.black,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                child: const Text('Apply',
                    style: TextStyle(
                        fontWeight: FontWeight.w800, fontSize: 15)),
              ),
            ),
            const SizedBox(height: 8),
          ]),
          ),
        ),
      ),
    );
  }

  Widget _modeTab(String label, bool active, VoidCallback onTap) =>
      Expanded(
        child: GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              color: active ? C.green : Colors.transparent,
              borderRadius: BorderRadius.circular(9)),
            child: Center(child: Text(label, style: TextStyle(
              color: active ? C.black : C.g1,
              fontWeight: FontWeight.w700, fontSize: 14))),
          ),
        ),
      );

  Widget _threshold({
    required Color color,
    required String label,
    required int value,
    required int min,
    required int max,
    required ValueChanged<int> onChanged,
  }) =>
      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: C.card, borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withOpacity(0.3))),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(width: 10, height: 10,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
            const SizedBox(width: 8),
            Text(label, style: TextStyle(
                color: color, fontWeight: FontWeight.w700, fontSize: 13)),
            const Spacer(),
            Text('${value ~/ 60}m ${value % 60}s',
                style: const TextStyle(color: C.white,
                    fontWeight: FontWeight.w800, fontSize: 14)),
          ]),
          SliderTheme(
            data: SliderThemeData(
              activeTrackColor: color,
              inactiveTrackColor: C.border,
              thumbColor: color,
              overlayColor: color.withOpacity(0.2),
              trackHeight: 3),
            child: Slider(
              value: value.toDouble(),
              min: min.toDouble(), max: max.toDouble(),
              onChanged: (v) => onChanged(v.toInt())),
          ),
        ]),
      );

  void _showEndDialog(BuildContext ctx) {
    showDialog(
      context: ctx,
      builder: (_) => AlertDialog(
        backgroundColor: C.card,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: C.border)),
        title: const Text('End Session?',
            style: TextStyle(color: C.white, fontWeight: FontWeight.w800)),
        content: const Text(
            'This will stop the timer and return to home.',
            style: TextStyle(color: C.g1, height: 1.5)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel',
                  style: TextStyle(color: C.g1))),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.popUntil(ctx, (r) => r.isFirst);
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: C.timerRed,
                foregroundColor: Colors.white),
            child: const Text('End Session'),
          ),
        ],
      ),
    );
  }

  void _showEndDayDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: C.card,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: C.border)),
        title: const Text('End Day?',
            style: TextStyle(color: C.white, fontWeight: FontWeight.w800)),
        content: Text(
            'This will reset the session counter from ${_Counter.value} to 0. Are you sure?',
            style: const TextStyle(color: C.g1, height: 1.5)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel',
                  style: TextStyle(color: C.g1))),
          ElevatedButton(
            onPressed: () {
              setState(() => _Counter.reset());
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: C.timerRed,
                foregroundColor: Colors.white),
            child: const Text('Reset Counter'),
          ),
        ],
      ),
    );
  }
}