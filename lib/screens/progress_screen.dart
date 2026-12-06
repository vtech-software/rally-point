import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/models.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/crisis.dart';
import 'checkin_sheet.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final now = DateTime.now();
    final byDay = {for (final c in state.checkIns) c.day: c};
    final last14 = List.generate(14, (i) {
      final d = now.subtract(Duration(days: 13 - i));
      return (d, byDay[dayKey(d)]);
    });
    final recent = last14.map((e) => e.$2).whereType<CheckIn>().toList();
    final avgSleep = recent.isEmpty
        ? null
        : recent.map((c) => c.sleepHours).reduce((a, b) => a + b) / recent.length;
    final avgStress = recent.isEmpty
        ? null
        : recent.map((c) => c.stress).reduce((a, b) => a + b) / recent.length;

    return Scaffold(
      appBar: AppBar(title: const Text('Progress'), actions: const [CrisisAction()]),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          Row(
            children: [
              Expanded(child: _Stat(label: 'Day streak', value: '${state.streak}')),
              const SizedBox(width: 8),
              Expanded(
                  child: _Stat(
                      label: 'Avg sleep (14 days)',
                      value: avgSleep == null ? '–' : '${avgSleep.toStringAsFixed(1)} h')),
              const SizedBox(width: 8),
              Expanded(
                  child: _Stat(
                      label: 'Avg stress',
                      value: avgStress == null ? '–' : '${avgStress.toStringAsFixed(1)}/5')),
            ],
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Mood, last 14 days',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  const Text('Taller bar = better day. Empty = no check-in.',
                      style: TextStyle(color: RP.muted, fontSize: 13)),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 140,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        for (final (d, c) in last14)
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 2),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  Container(
                                    height: c == null ? 4 : 20.0 * c.mood.score,
                                    decoration: BoxDecoration(
                                      color: c == null
                                          ? RP.border
                                          : (c.mood == Mood.rough ? RP.muted : RP.amber),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text('${d.day}',
                                      style: const TextStyle(fontSize: 10, color: RP.muted)),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          FutureBuilder<double?>(
            future: state.calmerRate(),
            builder: (context, snap) {
              final rate = snap.data;
              return Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  leading: const Icon(Icons.favorite_border, color: RP.amber),
                  title: const Text('After Help Now'),
                  subtitle: Text(
                    rate == null
                        ? 'Rate how you feel after an exercise to see what works for you.'
                        : 'You felt calmer after ${(rate * 100).round()}% of sessions.',
                    style: const TextStyle(color: RP.muted),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () => showCheckInSheet(context),
            icon: const Icon(Icons.edit_note),
            label: Text(state.todayCheckIn == null ? 'Check in for today' : 'Update today\'s check-in'),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;
  const _Stat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(fontSize: 12, color: RP.muted)),
          ],
        ),
      ),
    );
  }
}
