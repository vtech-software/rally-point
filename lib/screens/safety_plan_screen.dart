import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/models.dart';
import '../services/crisis_detector.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/crisis.dart';

/// Guided safety plan builder (Stanley-Brown model).
/// Wording should be reviewed by the clinical advisor before release.
class SafetyPlanScreen extends StatelessWidget {
  const SafetyPlanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(title: const Text('My safety plan'), actions: const [CrisisAction()]),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          const Text(
            'Build this on a good day so it\'s ready on a hard one. Work through it with your '
            'counselor or someone you trust if you can.',
            style: TextStyle(color: RP.muted, fontSize: 15, height: 1.4),
          ),
          const SizedBox(height: 16),
          for (final s in PlanSection.values) ...[
            _SectionCard(section: s, items: state.planFor(s)),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final PlanSection section;
  final List<PlanItem> items;
  const _SectionCard({required this.section, required this.items});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 8, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 26,
                  height: 26,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(color: RP.amberTint, shape: BoxShape.circle),
                  child: Text('${section.index + 1}',
                      style: const TextStyle(color: RP.amber, fontWeight: FontWeight.w700)),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(section.title,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                ),
                IconButton(
                  tooltip: 'Add to ${section.title}',
                  icon: const Icon(Icons.add_circle_outline, color: RP.amber),
                  onPressed: () => _add(context),
                ),
              ],
            ),
            if (items.isEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(36, 0, 8, 8),
                child: Text(section.hint, style: const TextStyle(color: RP.muted, fontSize: 14)),
              ),
            for (final item in items)
              Padding(
                padding: const EdgeInsets.only(left: 36),
                child: Row(
                  children: [
                    Expanded(child: Text(item.text, style: const TextStyle(fontSize: 15))),
                    IconButton(
                      tooltip: 'Remove',
                      icon: const Icon(Icons.close, size: 18, color: RP.muted),
                      onPressed: () => context.read<AppState>().removePlanItem(item),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _add(BuildContext context) async {
    final controller = TextEditingController();
    final text = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: RP.surface,
        title: Text(section.title),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLines: 3,
          minLines: 1,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(hintText: section.hint, hintMaxLines: 3),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: const Text('Add'),
          ),
        ],
      ),
    );
    if (text == null || text.isEmpty || !context.mounted) return;
    await context.read<AppState>().addPlanItem(section, text);
    if (context.mounted && CrisisDetector.containsCrisisLanguage(text)) {
      await showCrisisSheet(context, detected: true);
    }
  }
}
