import 'package:flutter/material.dart';

import '../services/launcher.dart';
import '../theme.dart';
import '../widgets/crisis.dart';
import 'help_now_screen.dart';
import 'safety_plan_screen.dart';

class ToolsScreen extends StatelessWidget {
  const ToolsScreen({super.key});

  void _open(BuildContext context, Technique t) => Navigator.of(context).push(
        MaterialPageRoute(fullscreenDialog: true, builder: (_) => HelpNowScreen(initial: t)),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tools'), actions: const [CrisisAction()]),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          const _Header('Get steady'),
          _ToolTile(
            icon: Icons.crop_square,
            title: 'Box breathing',
            subtitle: '4 rounds · about 1 minute',
            onTap: () => _open(context, Technique.breathe),
          ),
          _ToolTile(
            icon: Icons.visibility_outlined,
            title: '5-4-3-2-1 grounding',
            subtitle: 'Bring yourself back to the here and now',
            onTap: () => _open(context, Technique.ground),
          ),
          _ToolTile(
            icon: Icons.accessibility_new,
            title: 'Muscle release',
            subtitle: 'Tense and let go, head to toe · about 2 minutes',
            onTap: () => _open(context, Technique.release),
          ),
          _ToolTile(
            icon: Icons.nightlight_outlined,
            title: 'Woke from a nightmare',
            subtitle: 'Ground first, then slow your breathing',
            onTap: () => _open(context, Technique.ground),
          ),
          const SizedBox(height: 12),
          const _Header('Be ready'),
          _ToolTile(
            icon: Icons.shield_outlined,
            title: 'My safety plan',
            subtitle: 'Your steps for when things get hard',
            onTap: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => const SafetyPlanScreen())),
          ),
          const SizedBox(height: 12),
          const _Header('Get care'),
          _ToolTile(
            icon: Icons.location_on_outlined,
            title: 'Find a Vet Center',
            subtitle: 'Free, confidential counseling for veterans',
            onTap: () => Launcher.web('https://www.vetcenter.va.gov/'),
          ),
          _ToolTile(
            icon: Icons.local_hospital_outlined,
            title: 'Find VA mental health care',
            subtitle: 'VA locations near you',
            onTap: () => Launcher.web('https://www.va.gov/find-locations/'),
          ),
          _ToolTile(
            icon: Icons.menu_book_outlined,
            title: 'Learn about PTSD treatment',
            subtitle: 'National Center for PTSD',
            onTap: () => Launcher.web('https://www.ptsd.va.gov/'),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final String text;
  const _Header(this.text);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8, top: 4),
        child: Text(text.toUpperCase(),
            style: const TextStyle(
                color: RP.muted, fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 1.5)),
      );
}

class _ToolTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  const _ToolTile({required this.icon, required this.title, required this.subtitle, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Card(
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          leading: Icon(icon, color: RP.amber),
          title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
          subtitle: Text(subtitle, style: const TextStyle(color: RP.muted)),
          trailing: const Icon(Icons.chevron_right, color: RP.muted),
          onTap: onTap,
        ),
      ),
    );
  }
}
