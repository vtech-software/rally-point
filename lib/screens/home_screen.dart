import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/crisis.dart';
import 'buddies_screen.dart';
import 'checkin_sheet.dart';
import 'help_now_screen.dart';
import 'safety_plan_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatelessWidget {
  final void Function(int tab) onOpenTab;
  const HomeScreen({super.key, required this.onOpenTab});

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 5) return 'Up late? We\'re here.';
    if (h < 12) return 'Good morning.';
    if (h < 18) return 'Good afternoon.';
    return 'Good evening.';
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final today = state.todayCheckIn;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('RALLY POINT',
                        style: TextStyle(
                            color: RP.amber, fontWeight: FontWeight.w800, letterSpacing: 2, fontSize: 13)),
                    const SizedBox(height: 2),
                    Text(_greeting(), style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
              IconButton.filledTonal(
                tooltip: 'Settings',
                style: IconButton.styleFrom(backgroundColor: RP.surface, foregroundColor: RP.muted),
                icon: const Icon(Icons.settings_outlined),
                onPressed: () => Navigator.of(context)
                    .push(MaterialPageRoute(builder: (_) => const SettingsScreen())),
              ),
            ],
          ),
          const SizedBox(height: 18),
          _HelpNowButton(
            onTap: () => Navigator.of(context).push(
                MaterialPageRoute(fullscreenDialog: true, builder: (_) => const HelpNowScreen())),
          ),
          if (state.roughStretch) ...[
            const SizedBox(height: 14),
            _RoughStretchCard(onBuddies: () => onOpenTab(2)),
          ],
          const SizedBox(height: 18),
          _CheckInCard(today: today, streak: state.streak),
          const SizedBox(height: 18),
          Row(
            children: [
              const Expanded(
                child: Text('Battle buddies', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
              ),
              TextButton(onPressed: () => onOpenTab(2), child: const Text('Edit')),
            ],
          ),
          const SizedBox(height: 4),
          if (state.buddies.isEmpty)
            _EmptyBuddies(onAdd: () => onOpenTab(2))
          else
            SizedBox(
              height: 118,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: state.buddies.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (ctx, i) => BuddyTile(buddy: state.buddies[i]),
              ),
            ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: _Shortcut(
                  icon: Icons.shield_outlined,
                  label: 'My safety plan',
                  onTap: () => Navigator.of(context)
                      .push(MaterialPageRoute(builder: (_) => const SafetyPlanScreen())),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _Shortcut(
                  icon: Icons.self_improvement,
                  label: 'All tools',
                  onTap: () => onOpenTab(1),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          const CrisisBar(),
        ],
      ),
    );
  }
}

class _HelpNowButton extends StatelessWidget {
  final VoidCallback onTap;
  const _HelpNowButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'I need help now. Get steady in 60 seconds.',
      child: Material(
        color: RP.amber,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: const BoxDecoration(color: RP.bg, shape: BoxShape.circle),
                  child: const Icon(Icons.favorite_border, color: RP.amber, size: 26),
                ),
                const SizedBox(width: 16),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('I need help now',
                          style: TextStyle(color: RP.bg, fontSize: 26, fontWeight: FontWeight.w800)),
                      SizedBox(height: 2),
                      Text('Get steady in 60 seconds',
                          style: TextStyle(color: RP.bg, fontSize: 15, fontWeight: FontWeight.w500)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RoughStretchCard extends StatelessWidget {
  final VoidCallback onBuddies;
  const _RoughStretchCard({required this.onBuddies});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: RP.amberTint,
        border: Border.all(color: RP.amber),
        borderRadius: BorderRadius.circular(RP.radius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('It\'s been a rough few days.',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          const Text('Nobody should carry that alone. Want to reach out to someone, or look at your plan?',
              style: TextStyle(color: RP.muted, fontSize: 15, height: 1.35)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton(onPressed: onBuddies, child: const Text('Reach a buddy')),
              OutlinedButton(
                onPressed: () => Navigator.of(context)
                    .push(MaterialPageRoute(builder: (_) => const SafetyPlanScreen())),
                child: const Text('My safety plan'),
              ),
              OutlinedButton(
                onPressed: () => showCrisisSheet(context),
                child: const Text('Talk to someone now'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CheckInCard extends StatelessWidget {
  final CheckIn? today;
  final int streak;
  const _CheckInCard({required this.today, required this.streak});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text('How are you holding up?',
                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                ),
                const Text('Daily check-in', style: TextStyle(fontSize: 13, color: RP.muted)),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                for (final m in Mood.values) ...[
                  Expanded(
                    child: _MoodButton(
                      mood: m,
                      selected: today?.mood == m,
                      onTap: () => showCheckInSheet(context, initialMood: m),
                    ),
                  ),
                  if (m != Mood.values.last) const SizedBox(width: 6),
                ],
              ],
            ),
            const SizedBox(height: 12),
            Text(
              today == null
                  ? (streak > 0 ? '$streak-day streak · tap how you feel' : 'Takes 10 seconds')
                  : 'Slept ${_fmtHours(today!.sleepHours)} · $streak-day streak',
              style: const TextStyle(fontSize: 13, color: RP.muted),
            ),
          ],
        ),
      ),
    );
  }

  String _fmtHours(double h) => h == h.roundToDouble() ? '${h.toInt()} hrs' : '${h.toStringAsFixed(1)} hrs';
}

class _MoodButton extends StatelessWidget {
  final Mood mood;
  final bool selected;
  final VoidCallback onTap;
  const _MoodButton({required this.mood, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? RP.amberTint : RP.bg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: selected ? RP.amber : RP.border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: SizedBox(
          height: 52,
          child: Center(
            child: Text(mood.label,
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: selected ? RP.amber : RP.text)),
          ),
        ),
      ),
    );
  }
}

class _EmptyBuddies extends StatelessWidget {
  final VoidCallback onAdd;
  const _EmptyBuddies({required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: const Icon(Icons.person_add_alt_1, color: RP.amber),
        title: const Text('Add the people you trust'),
        subtitle: const Text('Reach them in one tap when it gets rough.',
            style: TextStyle(color: RP.muted)),
        onTap: onAdd,
      ),
    );
  }
}

class _Shortcut extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _Shortcut({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: RP.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Icon(icon, color: RP.amber, size: 22),
              const SizedBox(width: 10),
              Expanded(
                child: Text(label, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
