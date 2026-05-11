import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/w.dart';
import 'join_screen.dart';
import 'host_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            title: Row(children: [
              Container(
                width: 30, height: 30,
                decoration: BoxDecoration(
                    color: C.green, borderRadius: BorderRadius.circular(8)),
                child: const Center(child: Text('A', style: TextStyle(
                    color: C.black, fontWeight: FontWeight.w900, fontSize: 15)))),
              const SizedBox(width: 8),
              const Text('AION', style: TextStyle(
                  letterSpacing: 2, fontWeight: FontWeight.w900, fontSize: 16)),
            ]),
            actions: [
              IconButton(
                  icon: const Icon(Icons.notifications_none_rounded),
                  onPressed: () {}),
            ],
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(1),
              child: Container(height: 1, color: C.border)),
          ),

          SliverPadding(
            padding: const EdgeInsets.all(20),
            sliver: SliverList(delegate: SliverChildListDelegate([

              // Greeting
              Ani(child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                Text('Good morning,',
                    style: TextStyle(color: C.g1, fontSize: 14)),
                Text('Alex 👋', style: TextStyle(color: C.white, fontSize: 28,
                    fontWeight: FontWeight.w800, letterSpacing: -0.5)),
              ])),

              const SizedBox(height: 20),

              // Stats
              Ani(delay: const Duration(milliseconds: 80),
                child: Row(children: const [
                  StatBox(val: '12', lbl: 'Sessions', valColor: C.green),
                  SizedBox(width: 10),
                  StatBox(val: '4.9', lbl: 'Rating'),
                  SizedBox(width: 10),
                  StatBox(val: '98%', lbl: 'Completion'),
                ]),
              ),

              const SizedBox(height: 28),

              // Join with code card
              Ani(delay: const Duration(milliseconds: 120),
                child: GestureDetector(
                  onTap: () => Navigator.push(context, pushUp(const JoinScreen())),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: [
                        C.green.withValues(alpha: 0.14),
                        C.green.withValues(alpha: 0.04),
                      ], begin: Alignment.topLeft, end: Alignment.bottomRight),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: C.green.withValues(alpha: 0.3))),
                    child: Row(children: [
                      Container(
                        width: 52, height: 52,
                        decoration: BoxDecoration(
                          color: C.green.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(14)),
                        child: const Icon(Icons.qr_code_scanner_rounded,
                            color: C.green, size: 26)),
                      const SizedBox(width: 16),
                      const Expanded(child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                        Text('Join with Code', style: TextStyle(
                            color: C.white, fontWeight: FontWeight.w800,
                            fontSize: 16)),
                        SizedBox(height: 3),
                        Text('Enter your 8-digit session code',
                            style: TextStyle(color: C.g1, fontSize: 13)),
                      ])),
                      const Icon(Icons.arrow_forward_ios_rounded,
                          color: C.green, size: 16),
                    ]),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Host a session card
              Ani(delay: const Duration(milliseconds: 160),
                child: GestureDetector(
                  onTap: () => Navigator.push(context, pushRight(const HostScreen())),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: C.card,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: C.border)),
                    child: Row(children: [
                      Container(
                        width: 52, height: 52,
                        decoration: BoxDecoration(
                          color: C.timerYellow.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(14)),
                        child: const Icon(Icons.add_box_rounded,
                            color: C.timerYellow, size: 26)),
                      const SizedBox(width: 16),
                      const Expanded(child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                        Text('Host a Session', style: TextStyle(
                            color: C.white, fontWeight: FontWeight.w800,
                            fontSize: 16)),
                        SizedBox(height: 3),
                        Text('Create a room and set your timer',
                            style: TextStyle(color: C.g1, fontSize: 13)),
                      ])),
                      const Icon(Icons.arrow_forward_ios_rounded,
                          color: C.g2, size: 16),
                    ]),
                  ),
                ),
              ),

              const SizedBox(height: 28),

              // Recent sessions section
              Ani(delay: const Duration(milliseconds: 200),
                child: const SecLabel('Recent Sessions')),
              const SizedBox(height: 14),

              ...[
                {'name': 'Career Strategy Call', 'sub': 'Yesterday · 45 min', 'color': C.timerGreen},
                {'name': 'Focus Coaching', 'sub': '2 days ago · 60 min', 'color': C.timerYellow},
                {'name': 'Design Review', 'sub': '4 days ago · 30 min', 'color': C.timerGreen},
              ].asMap().entries.map((e) {
                final s = e.value;
                return Ani(
                  delay: Duration(milliseconds: 220 + e.key * 60),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: C.card,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: C.border)),
                    child: Row(children: [
                      Container(
                        width: 10, height: 40,
                        decoration: BoxDecoration(
                          color: s['color'] as Color,
                          borderRadius: BorderRadius.circular(4),
                          boxShadow: [BoxShadow(
                              color: (s['color'] as Color).withValues(alpha: 0.4),
                              blurRadius: 8)]),
                      ),
                      const SizedBox(width: 14),
                      Expanded(child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                        Text(s['name'] as String,
                            style: const TextStyle(color: C.white,
                                fontWeight: FontWeight.w600, fontSize: 14)),
                        const SizedBox(height: 3),
                        Text(s['sub'] as String,
                            style: const TextStyle(color: C.g2, fontSize: 12)),
                      ])),
                      const Icon(Icons.arrow_forward_ios_rounded,
                          color: C.g2, size: 13),
                    ]),
                  ),
                );
              }),

              const SizedBox(height: 20),
            ])),
          ),
        ],
      ),
    );
  }
}