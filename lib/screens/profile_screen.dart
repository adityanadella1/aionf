import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/w.dart';
import 'login_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(icon: const Icon(Icons.settings_outlined), onPressed: () {}),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: C.border),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          // Avatar
          Ani(child: Center(child: Column(children: [
            Stack(children: [
              Container(
                width: 86, height: 86,
                decoration: BoxDecoration(
                  color: C.green.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                  border: Border.all(color: C.green, width: 2),
                ),
                child: const Center(child: Text('A',
                    style: TextStyle(color: C.green, fontSize: 36, fontWeight: FontWeight.w900))),
              ),
              Positioned(bottom: 0, right: 0,
                child: Container(
                  width: 24, height: 24,
                  decoration: BoxDecoration(color: C.green, shape: BoxShape.circle,
                      border: Border.all(color: C.bg, width: 2)),
                  child: const Icon(Icons.edit_rounded, color: C.black, size: 12),
                ),
              ),
            ]),
            const SizedBox(height: 14),
            const Text('Alex Johnson', style: TextStyle(color: C.white,
                fontSize: 22, fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            const Text('alex@example.com', style: TextStyle(color: C.g1, fontSize: 14)),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: C.green.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: C.green.withValues(alpha: 0.3)),
              ),
              child: const Text('⭐  4.9 rating · 12 sessions',
                  style: TextStyle(color: C.green, fontSize: 13, fontWeight: FontWeight.w600)),
            ),
          ]))),

          const SizedBox(height: 24),

          // Stats
          Ani(delay: const Duration(milliseconds: 80),
            child: Row(children: const [
              StatBox(val: '12', lbl: 'Sessions', valColor: C.green),
              SizedBox(width: 10),
              StatBox(val: r'$840', lbl: 'Earned', valColor: C.timerYellow),
              SizedBox(width: 10),
              StatBox(val: '98%', lbl: 'Completion'),
            ]),
          ),

          const SizedBox(height: 24),

          // Menu
          Ani(delay: const Duration(milliseconds: 120),
            child: Column(children: [
              _item(Icons.history_rounded, 'Session History', () {}),
              _item(Icons.credit_card_rounded, 'Payment Methods', () {}),
              _item(Icons.notifications_outlined, 'Notifications', () {}),
              _item(Icons.shield_outlined, 'Privacy & Security', () {}),
              _item(Icons.help_outline_rounded, 'Help & Support', () {}),
            ]),
          ),

          const SizedBox(height: 12),

          // Sign out
          Ani(delay: const Duration(milliseconds: 180),
            child: GestureDetector(
              onTap: () => Navigator.pushReplacement(context, pushFade(const LoginScreen())),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: C.timerRed.withValues(alpha: 0.07),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: C.timerRed.withValues(alpha: 0.25)),
                ),
                child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Icon(Icons.logout_rounded, color: C.timerRed, size: 18),
                  SizedBox(width: 10),
                  Text('Sign Out', style: TextStyle(color: C.timerRed,
                      fontWeight: FontWeight.w700, fontSize: 15)),
                ]),
              ),
            ),
          ),
          const SizedBox(height: 20),
        ]),
      ),
    );
  }

  Widget _item(IconData icon, String label, VoidCallback onTap) =>
    GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: C.card, borderRadius: BorderRadius.circular(14),
            border: Border.all(color: C.border)),
        child: Row(children: [
          Icon(icon, color: C.g1, size: 20),
          const SizedBox(width: 14),
          Expanded(child: Text(label, style: const TextStyle(color: C.white,
              fontSize: 15, fontWeight: FontWeight.w500))),
          const Icon(Icons.arrow_forward_ios_rounded, color: C.g2, size: 14),
        ]),
      ),
    );
}