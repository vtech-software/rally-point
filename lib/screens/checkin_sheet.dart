import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/models.dart';
import '../state/app_state.dart';
import '../theme.dart';

Future<void> showCheckInSheet(BuildContext context, {Mood? initialMood}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: RP.bg,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _CheckInSheet(initialMood: initialMood),
  );
}

class _CheckInSheet extends StatefulWidget {
  final Mood? initialMood;
  const _CheckInSheet({this.initialMood});

  @override
  State<_CheckInSheet> createState() => _CheckInSheetState();
}

class _CheckInSheetState extends State<_CheckInSheet> {
  late Mood _mood;
  double _sleep = 6;
  int _stress = 3;

  @override
  void initState() {
    super.initState();
    final existing = context.read<AppState>().todayCheckIn;
    _mood = widget.initialMood ?? existing?.mood ?? Mood.okay;
    if (existing != null) {
      _sleep = existing.sleepHours;
      _stress = existing.stress;
    }
  }

  Future<void> _save() async {
    final state = context.read<AppState>();
    await state.saveCheckIn(CheckIn(
      day: dayKey(DateTime.now()),
      mood: _mood,
      sleepHours: _sleep,
      stress: _stress,
    ));
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Daily check-in', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
            const SizedBox(height: 16),
            const Text('Mood', style: TextStyle(color: RP.muted)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final m in Mood.values)
                  ChoiceChip(
                    label: Text(m.label),
                    selected: _mood == m,
                    onSelected: (_) => setState(() => _mood = m),
                    selectedColor: RP.amberTint,
                    labelStyle: TextStyle(color: _mood == m ? RP.amber : RP.text),
                    side: BorderSide(color: _mood == m ? RP.amber : RP.border),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            Text('Sleep last night: ${_sleep.toStringAsFixed(_sleep % 1 == 0 ? 0 : 1)} hrs',
                style: const TextStyle(color: RP.muted)),
            Slider(
              value: _sleep,
              min: 0,
              max: 12,
              divisions: 24,
              label: _sleep.toStringAsFixed(1),
              onChanged: (v) => setState(() => _sleep = v),
            ),
            const SizedBox(height: 6),
            Text('Stress level: $_stress of 5', style: const TextStyle(color: RP.muted)),
            Slider(
              value: _stress.toDouble(),
              min: 1,
              max: 5,
              divisions: 4,
              label: '$_stress',
              onChanged: (v) => setState(() => _stress = v.round()),
            ),
            const SizedBox(height: 12),
            FilledButton(onPressed: _save, child: const Text('Save check-in')),
          ],
        ),
      ),
    );
  }
}
