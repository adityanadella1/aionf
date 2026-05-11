import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';
import '../widgets/w.dart';
import 'waiting_screen.dart';

class HostScreen extends StatefulWidget {
  const HostScreen({super.key});
  @override
  State<HostScreen> createState() => _HostScreenState();
}

class _HostScreenState extends State<HostScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tab;
  final _nameCtrl = TextEditingController();

  // Duration state
  int _duration = 60;           // always in minutes (for presets)
  int _warnAt = 10;             // warning minutes before end
  bool _requireApproval = true;
  bool _allowRecording = true;
  final _presets = [15, 30, 45, 60, 90];

  // Manual time entry
  bool _manualMode = false;
  int _manualMins = 60;
  int _manualSecs = 0;
  final _minCtrl = TextEditingController(text: '60');
  final _secCtrl = TextEditingController(text: '00');

  // Effective total seconds
  int get _totalSeconds =>
      _manualMode ? (_manualMins * 60 + _manualSecs) : (_duration * 60);

  String get _displayDuration {
    if (_manualMode) {
      return _manualSecs > 0
          ? '${_manualMins}m ${_manualSecs.toString().padLeft(2, '0')}s'
          : '${_manualMins}m';
    }
    return '${_duration}m';
  }

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tab.dispose();
    _nameCtrl.dispose();
    _minCtrl.dispose();
    _secCtrl.dispose();
    super.dispose();
  }

  void _applyManual() {
    final m = int.tryParse(_minCtrl.text) ?? 0;
    final s = int.tryParse(_secCtrl.text) ?? 0;
    setState(() {
      _manualMins = m.clamp(0, 999);
      _manualSecs = s.clamp(0, 59);
      _manualMode = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Host a Session'),
        bottom: TabBar(
          controller: _tab,
          labelColor: C.green,
          unselectedLabelColor: C.g2,
          indicatorColor: C.green,
          indicatorSize: TabBarIndicatorSize.label,
          labelStyle:
              const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
          tabs: const [
            Tab(text: 'Name'),
            Tab(text: 'Timers'),
            Tab(text: 'Preview'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tab,
        physics: const NeverScrollableScrollPhysics(),
        children: [_nameTab(), _timerTab(), _previewTab()],
      ),
    );
  }

  // ── Tab 1: Name ─────────────────────────────────────────────────────────
  Widget _nameTab() => SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Ani(
              child: Text('Name the\nroom.',
                  style: TextStyle(
                      color: C.white,
                      fontSize: 38,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -1.5,
                      height: 1.1))),
          const SizedBox(height: 8),
          const Ani(
              delay: Duration(milliseconds: 60),
              child: Text('Give your session a clear, memorable name.',
                  style: TextStyle(color: C.g1, fontSize: 14, height: 1.5))),
          const SizedBox(height: 32),
          Ani(
            delay: const Duration(milliseconds: 100),
            child: LabelInput(
              label: 'Session Name',
              hint: 'e.g. Career Strategy Call',
              controller: _nameCtrl,
              onChange: (_) => setState(() {}),
            ),
          ),
          const SizedBox(height: 20),
          Ani(
            delay: const Duration(milliseconds: 140),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('QUICK PICKS',
                  style: TextStyle(
                      color: C.g2,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.4)),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  'Career Strategy Call',
                  'Focus Coaching',
                  'Design Review',
                  'Product Deep Dive',
                  'Startup Mentorship',
                  'Leadership Workshop',
                ].map((s) => GestureDetector(
                      onTap: () {
                        _nameCtrl.text = s;
                        setState(() {});
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                            color: _nameCtrl.text == s
                                ? C.green.withValues(alpha: 0.12)
                                : C.card,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                                color: _nameCtrl.text == s
                                    ? C.green
                                    : C.border)),
                        child: Text(s,
                            style: TextStyle(
                                color: _nameCtrl.text == s ? C.green : C.g1,
                                fontSize: 13,
                                fontWeight: FontWeight.w600)),
                      ),
                    )).toList(),
              ),
            ]),
          ),
          const SizedBox(height: 36),
          Ani(
            delay: const Duration(milliseconds: 180),
            child: Btn(
              label: 'Continue to Timers →',
              onTap: _nameCtrl.text.trim().isEmpty
                  ? null
                  : () => _tab.animateTo(1),
            ),
          ),
        ]),
      );

  // ── Tab 2: Timers ────────────────────────────────────────────────────────
  Widget _timerTab() => SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Ani(
              child: Text('Set your\ntimers.',
                  style: TextStyle(
                      color: C.white,
                      fontSize: 38,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -1.5,
                      height: 1.1))),
          const SizedBox(height: 6),
          Ani(
            delay: const Duration(milliseconds: 50),
            child: Text(
                _nameCtrl.text.isEmpty ? 'Your session' : _nameCtrl.text,
                style: const TextStyle(
                    color: C.green,
                    fontSize: 15,
                    fontWeight: FontWeight.w600)),
          ),

          const SizedBox(height: 32),

          // ── Duration card ────────────────────────────────────────────────
          Ani(
            delay: const Duration(milliseconds: 80),
            child: _sectionCard(
              icon: Icons.timer_outlined,
              title: 'Session Duration',
              subtitle: 'Choose a preset or enter manually',
              child: Column(children: [

                // Big display
                Center(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    transitionBuilder: (child, anim) =>
                        ScaleTransition(scale: anim, child: child),
                    child: Text(
                      key: ValueKey(_displayDuration),
                      _displayDuration,
                      style: const TextStyle(
                          color: C.green,
                          fontSize: 52,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -2),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // ── Mode toggle: Presets vs Manual ────────────────────────
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                      color: C.surface,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: C.border)),
                  child: Row(children: [
                    _tabChip('Presets', !_manualMode,
                        () => setState(() => _manualMode = false)),
                    _tabChip('Manual', _manualMode,
                        () => setState(() => _manualMode = true)),
                  ]),
                ),

                const SizedBox(height: 16),

                // ── Preset pills ──────────────────────────────────────────
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: !_manualMode
                      ? Column(key: const ValueKey('presets'), children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: _presets.map((d) {
                              final sel = !_manualMode && _duration == d;
                              return GestureDetector(
                                onTap: () => setState(() {
                                  _duration = d;
                                  _manualMode = false;
                                }),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  width: 56,
                                  height: 56,
                                  decoration: BoxDecoration(
                                    color: sel ? C.green : C.surface,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                        color: sel ? C.green : C.border),
                                    boxShadow: sel
                                        ? [
                                            BoxShadow(
                                                color: C.green.withValues(alpha: 0.3),
                                                blurRadius: 10)
                                          ]
                                        : [],
                                  ),
                                  child: Center(
                                    child: Text('${d}m',
                                        style: TextStyle(
                                            color: sel ? C.black : C.g1,
                                            fontWeight: FontWeight.w800,
                                            fontSize: 14)),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ])

                      // ── Manual input ──────────────────────────────────
                      : Column(key: const ValueKey('manual'), children: [
                          Row(children: [
                            // Minutes input
                            Expanded(
                              child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                const Text('MINUTES',
                                    style: TextStyle(
                                        color: C.g2,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 1.2)),
                                const SizedBox(height: 6),
                                Container(
                                  height: 64,
                                  decoration: BoxDecoration(
                                      color: C.surface,
                                      borderRadius:
                                          BorderRadius.circular(14),
                                      border:
                                          Border.all(color: C.green, width: 1.5)),
                                  child: TextField(
                                    controller: _minCtrl,
                                    textAlign: TextAlign.center,
                                    keyboardType: TextInputType.number,
                                    inputFormatters: [
                                      FilteringTextInputFormatter.digitsOnly,
                                      LengthLimitingTextInputFormatter(3),
                                    ],
                                    style: const TextStyle(
                                        color: C.green,
                                        fontSize: 28,
                                        fontWeight: FontWeight.w900),
                                    decoration: const InputDecoration(
                                        border: InputBorder.none,
                                        enabledBorder: InputBorder.none,
                                        focusedBorder: InputBorder.none,
                                        filled: false,
                                        hintText: '00',
                                        hintStyle: TextStyle(
                                            color: C.g2, fontSize: 28)),
                                    onChanged: (_) => _applyManual(),
                                  ),
                                ),
                              ]),
                            ),

                            // Colon
                            Padding(
                              padding:
                                  const EdgeInsets.fromLTRB(10, 20, 10, 0),
                              child: const Text(':',
                                  style: TextStyle(
                                      color: C.g1,
                                      fontSize: 32,
                                      fontWeight: FontWeight.w900)),
                            ),

                            // Seconds input
                            Expanded(
                              child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                const Text('SECONDS',
                                    style: TextStyle(
                                        color: C.g2,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 1.2)),
                                const SizedBox(height: 6),
                                Container(
                                  height: 64,
                                  decoration: BoxDecoration(
                                      color: C.surface,
                                      borderRadius:
                                          BorderRadius.circular(14),
                                      border: Border.all(
                                          color: C.border, width: 1.5)),
                                  child: TextField(
                                    controller: _secCtrl,
                                    textAlign: TextAlign.center,
                                    keyboardType: TextInputType.number,
                                    inputFormatters: [
                                      FilteringTextInputFormatter.digitsOnly,
                                      LengthLimitingTextInputFormatter(2),
                                    ],
                                    style: const TextStyle(
                                        color: C.white,
                                        fontSize: 28,
                                        fontWeight: FontWeight.w900),
                                    decoration: const InputDecoration(
                                        border: InputBorder.none,
                                        enabledBorder: InputBorder.none,
                                        focusedBorder: InputBorder.none,
                                        filled: false,
                                        hintText: '00',
                                        hintStyle: TextStyle(
                                            color: C.g2, fontSize: 28)),
                                    onChanged: (v) {
                                      // Auto clamp seconds to 59
                                      final s = int.tryParse(v) ?? 0;
                                      if (s > 59) {
                                        _secCtrl.text = '59';
                                        _secCtrl.selection =
                                            TextSelection.collapsed(
                                                offset:
                                                    _secCtrl.text.length);
                                      }
                                      _applyManual();
                                    },
                                  ),
                                ),
                              ]),
                            ),
                          ]),

                          const SizedBox(height: 12),

                          // Quick-add buttons for manual
                          Row(children: [
                            _quickAdd('+1m', 60),
                            const SizedBox(width: 8),
                            _quickAdd('+5m', 300),
                            const SizedBox(width: 8),
                            _quickAdd('+10m', 600),
                            const SizedBox(width: 8),
                            _quickAdd('+30m', 1800),
                          ]),
                        ]),
                ),
              ]),
            ),
          ),

          const SizedBox(height: 16),

          // ── Warning Timer ────────────────────────────────────────────────
          Ani(
            delay: const Duration(milliseconds: 130),
            child: _sectionCard(
              icon: Icons.warning_amber_rounded,
              title: 'Warning Timer',
              subtitle: 'Alert before session ends',
              accentColor: C.timerYellow,
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                _timerTimeline(),
                const SizedBox(height: 20),
                Row(children: [
                  Text('$_warnAt',
                      style: const TextStyle(
                          color: C.timerYellow,
                          fontWeight: FontWeight.w900,
                          fontSize: 40,
                          letterSpacing: -1)),
                  const SizedBox(width: 8),
                  const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text('minutes',
                        style: TextStyle(
                            color: C.g1,
                            fontSize: 14,
                            fontWeight: FontWeight.w600)),
                    Text('before end',
                        style: TextStyle(color: C.g2, fontSize: 12)),
                  ]),
                  const Spacer(),
                  _adjBtn('−',
                      () => setState(() => _warnAt = (_warnAt - 1).clamp(1, 60))),
                  const SizedBox(width: 10),
                  _adjBtn('+',
                      () => setState(() => _warnAt = (_warnAt + 1).clamp(1, 60))),
                ]),
                const SizedBox(height: 12),
                Row(children: [
                  _phasePill(C.timerGreen, 'Green\nFull time'),
                  const SizedBox(width: 8),
                  _phasePill(C.timerYellow, 'Yellow\n$_warnAt min left'),
                  const SizedBox(width: 8),
                  _phasePill(C.timerOrange, 'Orange\n2 min left'),
                  const SizedBox(width: 8),
                  _phasePill(C.timerRed, 'Red\nExpired'),
                ]),
              ]),
            ),
          ),

          const SizedBox(height: 16),

          // ── Options ──────────────────────────────────────────────────────
          Ani(
            delay: const Duration(milliseconds: 180),
            child: _sectionCard(
              icon: Icons.tune_rounded,
              title: 'Session Options',
              subtitle: 'Control how guests join',
              child: Column(children: [
                _toggle(
                    'Require guest approval',
                    'You manually admit each guest',
                    _requireApproval,
                    (v) => setState(() => _requireApproval = v)),
                const Divider(color: C.border, height: 24),
                _toggle(
                    'Allow recording',
                    'Guests can record this session',
                    _allowRecording,
                    (v) => setState(() => _allowRecording = v)),
              ]),
            ),
          ),

          const SizedBox(height: 28),

          Ani(
            delay: const Duration(milliseconds: 220),
            child: Btn(
              label: 'Preview & Generate →',
              icon: Icons.bolt_rounded,
              onTap: _totalSeconds > 0 ? () => _tab.animateTo(2) : null,
            ),
          ),
        ]),
      );

  // ── Tab 3: Preview ────────────────────────────────────────────────────────
  Widget _previewTab() => SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Ani(
              child: Text('Preview and\ngenerate.',
                  style: TextStyle(
                      color: C.white,
                      fontSize: 38,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -1.5,
                      height: 1.1))),
          const SizedBox(height: 8),
          const Ani(
              delay: Duration(milliseconds: 60),
              child: Text('Review your session before going live.',
                  style: TextStyle(color: C.g1, fontSize: 14, height: 1.5))),
          const SizedBox(height: 28),

          // Preview card
          Ani(
            delay: const Duration(milliseconds: 100),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                  color: C.card,
                  borderRadius: BorderRadius.circular(20),
                  border:
                      Border.all(color: C.green.withValues(alpha: 0.4), width: 1.5)),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Row(children: [
                  Dot(color: C.green),
                  const SizedBox(width: 8),
                  const Text('ROOM PREVIEW',
                      style: TextStyle(
                          color: C.green,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.2)),
                ]),
                const SizedBox(height: 14),
                Text(
                    _nameCtrl.text.isEmpty
                        ? 'Unnamed Session'
                        : _nameCtrl.text,
                    style: const TextStyle(
                        color: C.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5)),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                      color: C.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: C.border)),
                  child: Column(children: [
                    Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                      Text(_displayDuration,
                          style: const TextStyle(
                              color: C.white,
                              fontSize: 28,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -1)),
                      Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                              color: C.timerGreen.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(8)),
                          child: const Text('READY',
                              style: TextStyle(
                                  color: C.timerGreen,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1))),
                    ]),
                    const SizedBox(height: 10),
                    ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                            value: 1.0,
                            backgroundColor: C.border,
                            valueColor:
                                const AlwaysStoppedAnimation(C.timerGreen),
                            minHeight: 4)),
                  ]),
                ),
                const SizedBox(height: 14),
                Row(children: [
                  _infoChip(Icons.timer_outlined, _displayDuration),
                  const SizedBox(width: 8),
                  _infoChip(Icons.warning_amber_rounded, '$_warnAt min warn'),
                  const SizedBox(width: 8),
                  _infoChip(
                      _requireApproval
                          ? Icons.lock_outline
                          : Icons.lock_open_outlined,
                      _requireApproval ? 'Approval on' : 'Open'),
                ]),
              ]),
            ),
          ),

          const SizedBox(height: 20),

          Ani(
            delay: const Duration(milliseconds: 160),
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                  color: C.card,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: C.border)),
              child: Column(children: [
                _summRow('Session Name',
                    _nameCtrl.text.isEmpty ? 'Unnamed Session' : _nameCtrl.text),
                const Divider(color: C.border, height: 18),
                _summRow('Duration', _displayDuration),
                const Divider(color: C.border, height: 18),
                _summRow('Warning at', '$_warnAt min before end'),
                const Divider(color: C.border, height: 18),
                _summRow('Approval', _requireApproval ? 'Required' : 'Open'),
                const Divider(color: C.border, height: 18),
                _summRow('Recording', _allowRecording ? 'Allowed' : 'Disabled'),
              ]),
            ),
          ),

          const SizedBox(height: 28),

          Ani(
            delay: const Duration(milliseconds: 200),
            child: Btn(
              label: 'Generate Room',
              icon: Icons.bolt_rounded,
              onTap: () => Navigator.push(
                  context,
                  pushUp(WaitingScreen(
                    roomName: _nameCtrl.text.isEmpty
                        ? 'Unnamed Session'
                        : _nameCtrl.text,
                    duration: _totalSeconds ~/ 60,
                  ))),
            ),
          ),
          const SizedBox(height: 12),
          Ani(
            delay: const Duration(milliseconds: 230),
            child: OutBtn(
                label: 'Back & Edit', onTap: () => _tab.animateTo(1)),
          ),
        ]),
      );

  // ── Helpers ───────────────────────────────────────────────────────────────

  Widget _tabChip(String label, bool active, VoidCallback onTap) => Expanded(
        child: GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
                color: active ? C.green : Colors.transparent,
                borderRadius: BorderRadius.circular(8)),
            child: Center(
              child: Text(label,
                  style: TextStyle(
                      color: active ? C.black : C.g1,
                      fontWeight: FontWeight.w700,
                      fontSize: 13)),
            ),
          ),
        ),
      );

  Widget _quickAdd(String label, int secs) => Expanded(
        child: GestureDetector(
          onTap: () {
            final total = (_manualMins * 60 + _manualSecs) + secs;
            final m = total ~/ 60;
            final s = total % 60;
            _minCtrl.text = '$m';
            _secCtrl.text = s.toString().padLeft(2, '0');
            _applyManual();
          },
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
                color: C.surface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: C.border)),
            child: Center(
              child: Text(label,
                  style: const TextStyle(
                      color: C.green,
                      fontSize: 12,
                      fontWeight: FontWeight.w700)),
            ),
          ),
        ),
      );

  Widget _timerTimeline() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: SizedBox(
        height: 8,
        child: Row(children: [
          Expanded(
            flex: (_duration - _warnAt).clamp(1, 999),
            child: Container(
                decoration: const BoxDecoration(color: C.timerGreen)),
          ),
          Expanded(
            flex: (_warnAt * 0.6).toInt().clamp(1, _warnAt),
            child: Container(
                decoration: const BoxDecoration(color: C.timerYellow)),
          ),
          Expanded(
            flex: 1,
            child: Container(
                decoration: const BoxDecoration(color: C.timerOrange)),
          ),
          Expanded(
            flex: 1,
            child: Container(
                decoration: const BoxDecoration(color: C.timerRed)),
          ),
        ]),
      ),
    );
  }

  Widget _phasePill(Color color, String label) => Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: color.withValues(alpha: 0.3))),
          child: Column(children: [
            Container(
                width: 10,
                height: 10,
                decoration:
                    BoxDecoration(color: color, shape: BoxShape.circle)),
            const SizedBox(height: 5),
            Text(label,
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: color,
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    height: 1.3)),
          ]),
        ),
      );

  Widget _sectionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Widget child,
    Color? accentColor,
  }) {
    final color = accentColor ?? C.green;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
          color: C.card,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: C.border)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10)),
              child: Icon(icon, color: color, size: 18)),
          const SizedBox(width: 12),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title,
                style: const TextStyle(
                    color: C.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 15)),
            Text(subtitle,
                style: const TextStyle(color: C.g2, fontSize: 12)),
          ]),
        ]),
        const SizedBox(height: 18),
        child,
      ]),
    );
  }

  Widget _adjBtn(String l, VoidCallback onTap) => GestureDetector(
        onTap: onTap,
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
              color: C.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: C.border)),
          child: Center(
              child: Text(l,
                  style: const TextStyle(
                      color: C.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w700))),
        ),
      );

  Widget _toggle(String title, String sub, bool val,
          ValueChanged<bool> onChange) =>
      Row(children: [
        Expanded(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
          Text(title,
              style: const TextStyle(
                  color: C.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 14)),
          Text(sub, style: const TextStyle(color: C.g2, fontSize: 12)),
        ])),
        Switch(
            value: val,
            onChanged: onChange,
            activeThumbColor: C.green,
            activeTrackColor: C.green.withValues(alpha: 0.25),
            inactiveThumbColor: C.g2,
            inactiveTrackColor: C.border),
      ]);

  Widget _infoChip(IconData ic, String t) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
            color: C.surface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: C.border)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(ic, color: C.g2, size: 12),
          const SizedBox(width: 4),
          Text(t, style: const TextStyle(color: C.g2, fontSize: 11)),
        ]),
      );

  Widget _summRow(String l, String v) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(l, style: const TextStyle(color: C.g1, fontSize: 13)),
          Flexible(
              child: Text(v,
                  style: const TextStyle(
                      color: C.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 13),
                  overflow: TextOverflow.ellipsis)),
        ]);
}