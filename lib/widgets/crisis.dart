import 'package:flutter/material.dart';

import '../services/launcher.dart';
import '../theme.dart';

/// Full crisis support sheet (Tier 3). Never auto-dials; the user chooses.
Future<void> showCrisisSheet(BuildContext context, {bool detected = false}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: RP.bg,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                    color: RP.border, borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              detected ? 'It sounds like things are really heavy right now.' : 'Talk to someone now',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            const Text(
              'The Veterans Crisis Line is free, confidential and open 24/7. Many responders are veterans. '
              'You don\'t need to be enrolled in VA benefits or health care.',
              style: TextStyle(fontSize: 16, color: RP.muted, height: 1.4),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: Launcher.callCrisisLine,
              icon: const Icon(Icons.phone),
              label: const Text('Call 988, then press 1'),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: Launcher.textCrisisLine,
              icon: const Icon(Icons.sms_outlined),
              label: const Text('Text 838255'),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: Launcher.openCrisisWebsite,
              icon: const Icon(Icons.chat_bubble_outline),
              label: const Text('Chat online'),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: Launcher.call911,
              style: OutlinedButton.styleFrom(foregroundColor: const Color(0xFFFF8A80)),
              icon: const Icon(Icons.local_hospital_outlined),
              label: const Text('In immediate danger: call 911'),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Compact crisis bar shown on the home screen.
class CrisisBar extends StatelessWidget {
  const CrisisBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
      decoration: BoxDecoration(
        border: Border.all(color: RP.border),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Veterans Crisis Line · 24/7',
                    style: TextStyle(fontSize: 13, color: RP.muted)),
                SizedBox(height: 2),
                Text('Dial 988, then press 1',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          _SmallButton(label: 'Call', filled: true, onTap: Launcher.callCrisisLine),
          const SizedBox(width: 6),
          _SmallButton(label: 'Text', onTap: Launcher.textCrisisLine),
        ],
      ),
    );
  }
}

class _SmallButton extends StatelessWidget {
  final String label;
  final bool filled;
  final VoidCallback onTap;
  const _SmallButton({required this.label, required this.onTap, this.filled = false});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: filled ? RP.text : RP.border,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 44, minWidth: 56),
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Text(label,
              style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  color: filled ? RP.bg : RP.text)),
        ),
      ),
    );
  }
}

/// App bar action that opens the crisis sheet. Put on every screen.
class CrisisAction extends StatelessWidget {
  const CrisisAction({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Talk to someone now',
      icon: const Icon(Icons.support_agent, color: RP.amber),
      onPressed: () => showCrisisSheet(context),
    );
  }
}
