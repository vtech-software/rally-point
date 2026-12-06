import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config.dart';
import '../state/app_state.dart';
import '../theme.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 40, 24, 24),
          children: [
            const Text('RALLY POINT',
                style: TextStyle(
                    color: RP.amber, fontWeight: FontWeight.w800, letterSpacing: 2, fontSize: 14)),
            const SizedBox(height: 12),
            const Text('Welcome. You\'re not alone in this.',
                style: TextStyle(fontSize: 30, fontWeight: FontWeight.w700, height: 1.15)),
            const SizedBox(height: 16),
            const Text(
              'Rally Point gives you fast tools to get steady when stress, memories or anxiety hit, '
              'and a quick way to reach the people you trust.',
              style: TextStyle(fontSize: 17, color: RP.muted, height: 1.4),
            ),
            const SizedBox(height: 28),
            const _Point(icon: Icons.lock_outline, title: 'Private by default',
                body: 'No account. Everything you enter stays encrypted on this phone.'),
            const _Point(icon: Icons.volunteer_activism_outlined, title: 'Free for every veteran',
                body: 'Every feature is free. No ads, no subscriptions.'),
            const _Point(icon: Icons.medical_services_outlined, title: 'Not a replacement for care',
                body: 'Rally Point supports you. It does not diagnose or treat any condition, '
                    'and it is not a substitute for professional care or emergency services.'),
            const _Point(icon: Icons.support_agent, title: 'Help is always one tap away',
                body: 'Veterans Crisis Line: dial 988 then press 1, or text 838255. '
                    'In immediate danger, call 911.'),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () => context.read<AppState>().completeOnboarding(),
              child: const Text('I understand. Let\'s go.'),
            ),
            const SizedBox(height: 16),
            const Text(AppConfig.copyright,
                textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: RP.muted)),
          ],
        ),
      ),
    );
  }
}

class _Point extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;
  const _Point({required this.icon, required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: RP.amber, size: 26),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(body, style: const TextStyle(fontSize: 15, color: RP.muted, height: 1.35)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
