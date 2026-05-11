import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';
import '../widgets/w.dart';
import 'shell.dart';

class _Country {
  final String name, flag, code;
  const _Country(this.name, this.flag, this.code);
}

const _allCountries = [
  _Country('India', '🇮🇳', '+91'),
  _Country('United States', '🇺🇸', '+1'),
  _Country('United Kingdom', '🇬🇧', '+44'),
  _Country('Canada', '🇨🇦', '+1'),
  _Country('Australia', '🇦🇺', '+61'),
  _Country('Germany', '🇩🇪', '+49'),
  _Country('France', '🇫🇷', '+33'),
  _Country('Japan', '🇯🇵', '+81'),
  _Country('China', '🇨🇳', '+86'),
  _Country('Singapore', '🇸🇬', '+65'),
  _Country('UAE', '🇦🇪', '+971'),
  _Country('Brazil', '🇧🇷', '+55'),
  _Country('South Africa', '🇿🇦', '+27'),
  _Country('Nigeria', '🇳🇬', '+234'),
  _Country('Pakistan', '🇵🇰', '+92'),
  _Country('Bangladesh', '🇧🇩', '+880'),
  _Country('Indonesia', '🇮🇩', '+62'),
  _Country('Philippines', '🇵🇭', '+63'),
  _Country('Italy', '🇮🇹', '+39'),
  _Country('Spain', '🇪🇸', '+34'),
  _Country('Netherlands', '🇳🇱', '+31'),
  _Country('Sweden', '🇸🇪', '+46'),
  _Country('New Zealand', '🇳🇿', '+64'),
  _Country('Mexico', '🇲🇽', '+52'),
  _Country('Argentina', '🇦🇷', '+54'),
];

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phone = TextEditingController();
  final _otpCtrls = List.generate(4, (_) => TextEditingController());
  final _otpFocus = List.generate(4, (_) => FocusNode());
  bool _otpSent = false;
  bool _loading = false;
  _Country _country = _allCountries[0];

  String get _otp => _otpCtrls.map((c) => c.text).join();

  void _sendOtp() async {
    if (_phone.text.length < 10) return;
    setState(() => _loading = true);
    await Future.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;
    setState(() { _loading = false; _otpSent = true; });
    Future.delayed(const Duration(milliseconds: 100), () {
      if (mounted) _otpFocus[0].requestFocus();
    });
  }

  void _verify() async {
    if (_otp.length < 4) return;
    setState(() => _loading = true);
    await Future.delayed(const Duration(milliseconds: 1300));
    if (!mounted) return;
    Navigator.pushReplacement(context, pushFade(const Shell()));
  }

  void _onOtpType(int i, String val) {
    if (val.isNotEmpty && i < 3) _otpFocus[i + 1].requestFocus();
    if (val.isEmpty && i > 0) _otpFocus[i - 1].requestFocus();
    setState(() {});
  }

  void _showCountryPicker() {
    final searchCtrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: C.surface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) {
          final q = searchCtrl.text.toLowerCase();
          final list = _allCountries
              .where((c) =>
                  c.name.toLowerCase().contains(q) || c.code.contains(q))
              .toList();
          return DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.75,
            maxChildSize: 0.92,
            minChildSize: 0.4,
            builder: (_, sc) => Column(children: [
              Container(
                  margin: const EdgeInsets.symmetric(vertical: 10),
                  width: 36, height: 4,
                  decoration: BoxDecoration(
                      color: C.g2, borderRadius: BorderRadius.circular(2))),
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 4, 20, 12),
                child: Row(children: [
                  Text('Select Country', style: TextStyle(
                      color: C.white, fontSize: 18, fontWeight: FontWeight.w800)),
                ]),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TextField(
                  controller: searchCtrl,
                  style: const TextStyle(color: C.white),
                  decoration: const InputDecoration(
                    hintText: 'Search country or code...',
                    prefixIcon: Icon(Icons.search_rounded, color: C.g2, size: 20)),
                  onChanged: (_) => setModal(() {}),
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: ListView.builder(
                  controller: sc,
                  itemCount: list.length,
                  itemBuilder: (_, i) {
                    final c = list[i];
                    final sel = c.name == _country.name;
                    return GestureDetector(
                      onTap: () {
                        setState(() => _country = c);
                        Navigator.pop(ctx);
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        margin: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 3),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 13),
                        decoration: BoxDecoration(
                          color: sel
                              ? C.green.withValues(alpha: 0.1)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: sel
                                  ? C.green.withValues(alpha: 0.35)
                                  : Colors.transparent)),
                        child: Row(children: [
                          Text(c.flag,
                              style: const TextStyle(fontSize: 22)),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Text(c.name,
                                style: TextStyle(
                                    color: sel ? C.green : C.white,
                                    fontWeight: sel
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    fontSize: 15)),
                          ),
                          Text(c.code,
                              style: TextStyle(
                                  color: sel ? C.green : C.g2,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14)),
                          if (sel) ...[
                            const SizedBox(width: 10),
                            const Icon(Icons.check_circle_rounded,
                                color: C.green, size: 18),
                          ],
                        ]),
                      ),
                    );
                  },
                ),
              ),
            ]),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _phone.dispose();
    for (final c in _otpCtrls) {
      c.dispose();
    }
    for (final f in _otpFocus) {
      f.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            // Logo
            Ani(child: Row(children: [
              Container(
                width: 38, height: 38,
                decoration: BoxDecoration(
                    color: C.green,
                    borderRadius: BorderRadius.circular(10)),
                child: const Center(
                    child: Text('A', style: TextStyle(
                        color: C.black,
                        fontWeight: FontWeight.w900,
                        fontSize: 20)))),
              const SizedBox(width: 10),
              const Text('AION', style: TextStyle(
                  color: C.white, fontSize: 20,
                  fontWeight: FontWeight.w900, letterSpacing: 3)),
            ])),

            const SizedBox(height: 52),

            Ani(
              delay: const Duration(milliseconds: 80),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: Align(
                  key: ValueKey(_otpSent),
                  alignment: Alignment.centerLeft,
                  child: Text(
                    _otpSent ? 'Check your\nphone.' : 'One expert.\nOne hour.',
                    style: const TextStyle(color: C.white, fontSize: 42,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -1.5, height: 1.1)),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Ani(
              delay: const Duration(milliseconds: 120),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: Align(
                  key: ValueKey('sub$_otpSent'),
                  alignment: Alignment.centerLeft,
                  child: Text(
                    _otpSent
                        ? 'Enter the 4-digit code sent to ${_country.code} ${_phone.text}'
                        : 'Real impact. Enter your number to get started.',
                    style: const TextStyle(
                        color: C.g1, fontSize: 15, height: 1.55)),
                ),
              ),
            ),

            const SizedBox(height: 40),

            // ── Phase 1: Phone ────────────────────────────────────────────
            if (!_otpSent) ...[
              Ani(
                delay: const Duration(milliseconds: 160),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  const Text('Phone Number', style: TextStyle(
                      color: C.g1, fontSize: 12,
                      fontWeight: FontWeight.w600, letterSpacing: 0.3)),
                  const SizedBox(height: 8),
                  Row(children: [
                    // Country picker
                    GestureDetector(
                      onTap: _showCountryPicker,
                      child: Container(
                        height: 54,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                            color: C.card,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: C.border)),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          Text(_country.flag,
                              style: const TextStyle(fontSize: 20)),
                          const SizedBox(width: 6),
                          Text(_country.code, style: const TextStyle(
                              color: C.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 14)),
                          const SizedBox(width: 4),
                          const Icon(Icons.expand_more_rounded,
                              color: C.g2, size: 20),
                        ]),
                      ),
                    ),
                    const SizedBox(width: 10),
                    // Phone input — max 10 digits
                    Expanded(
                      child: SizedBox(
                        height: 54,
                        child: TextField(
                          controller: _phone,
                          keyboardType: TextInputType.phone,
                          maxLength: 10, // ← max 10 digits
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(10),
                          ],
                          style: const TextStyle(
                              color: C.white, fontSize: 15,
                              fontWeight: FontWeight.w500),
                          decoration: const InputDecoration(
                            hintText: 'Phone number',
                            counterText: '', // hide the counter
                            contentPadding: EdgeInsets.symmetric(
                                horizontal: 16, vertical: 16)),
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                    ),
                  ]),
                  // digit counter hint
                  const SizedBox(height: 6),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      '${_phone.text.length}/10',
                      style: TextStyle(
                          color: _phone.text.length == 10
                              ? C.green
                              : C.g2,
                          fontSize: 11,
                          fontWeight: FontWeight.w600),
                    ),
                  ),
                ]),
              ),

              const SizedBox(height: 28),

              Ani(
                delay: const Duration(milliseconds: 200),
                child: Btn(
                  label: 'Send OTP',
                  loading: _loading,
                  onTap: _phone.text.length == 10 ? _sendOtp : null,
                ),
              ),
            ],

            // ── Phase 2: OTP ──────────────────────────────────────────────
            if (_otpSent) ...[
              Ani(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Row(children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                          color: C.green.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(12),
                          border:
                              Border.all(color: C.green.withValues(alpha: 0.3))),
                      child: Row(children: [
                        Text(_country.flag,
                            style: const TextStyle(fontSize: 16)),
                        const SizedBox(width: 8),
                        Text('${_country.code} ${_phone.text}',
                            style: const TextStyle(
                                color: C.green,
                                fontWeight: FontWeight.w700,
                                fontSize: 14)),
                      ]),
                    ),
                    const SizedBox(width: 12),
                    GestureDetector(
                      onTap: () => setState(() {
                        _otpSent = false;
                        for (final c in _otpCtrls) {
                          c.clear();
                        }
                      }),
                      child: const Text('Change',
                          style: TextStyle(
                              color: C.g2,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              decoration: TextDecoration.underline,
                              decorationColor: C.g2)),
                    ),
                  ]),

                  const SizedBox(height: 32),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(4, (i) {
                      final filled = _otpCtrls[i].text.isNotEmpty;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.symmetric(horizontal: 8),
                        width: 64, height: 72,
                        decoration: BoxDecoration(
                            color: filled
                                ? C.green.withValues(alpha: 0.1)
                                : C.card,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                                color: filled ? C.green : C.border,
                                width: filled ? 2 : 1),
                            boxShadow: filled
                                ? [BoxShadow(
                                    color: C.green.withValues(alpha: 0.2),
                                    blurRadius: 14)]
                                : []),
                        child: TextField(
                          controller: _otpCtrls[i],
                          focusNode: _otpFocus[i],
                          textAlign: TextAlign.center,
                          maxLength: 1,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly
                          ],
                          style: const TextStyle(
                              color: C.green,
                              fontSize: 28,
                              fontWeight: FontWeight.w900),
                          decoration: const InputDecoration(
                              counterText: '',
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              filled: false,
                              contentPadding: EdgeInsets.zero),
                          onChanged: (v) => _onOtpType(i, v),
                        ),
                      );
                    }),
                  ),
                ]),
              ),

              const SizedBox(height: 32),

              Ani(
                delay: const Duration(milliseconds: 80),
                child: Btn(
                  label: 'Verify & Continue →',
                  loading: _loading,
                  onTap: _otp.length == 4 ? _verify : null,
                ),
              ),

              const SizedBox(height: 20),

              Ani(
                delay: const Duration(milliseconds: 120),
                child: Center(
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        for (final c in _otpCtrls) {
                          c.clear();
                        }
                      });
                      _sendOtp();
                    },
                    child: const Text.rich(TextSpan(children: [
                      TextSpan(
                          text: "Didn't receive it? ",
                          style: TextStyle(color: C.g1, fontSize: 14)),
                      TextSpan(
                          text: 'Resend OTP',
                          style: TextStyle(
                              color: C.green,
                              fontSize: 14,
                              fontWeight: FontWeight.w700)),
                    ])),
                  ),
                ),
              ),
            ],

            const SizedBox(height: 48),

            Ani(
              delay: const Duration(milliseconds: 280),
              child: Column(children: [
                Row(children: [
                  const Expanded(child: Divider(color: C.border)),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 14),
                    child: Text('secure · encrypted',
                        style: TextStyle(color: C.g2, fontSize: 12))),
                  const Expanded(child: Divider(color: C.border)),
                ]),
                const SizedBox(height: 16),
                const Text(
                  'By continuing you agree to our Terms of Service\nand Privacy Policy.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: C.g2, fontSize: 12, height: 1.6)),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}