import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/crisis.dart';
import 'safety_plan_screen.dart';
import 'support_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _confirmDelete(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: RP.surface,
        title: const Text('Delete all my data?'),
        content: const Text(
            'This permanently erases your check-ins, battle buddies and safety plan from this phone. '
            'It can\'t be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFFFF8A80)),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete everything'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    await context.read<AppState>().deleteAllData();
    if (context.mounted) Navigator.of(context).popUntil((r) => r.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings'), actions: const [CrisisAction()]),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 32),
        children: [
          _tile(context, Icons.shield_outlined, 'My safety plan',
              () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SafetyPlanScreen()))),
          _tile(context, Icons.coffee_outlined, 'Support Rally Point',
              () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SupportScreen()))),
          _tile(context, Icons.lock_outline, 'Privacy', () => _showPrivacy(context)),
          _tile(context, Icons.info_outline, 'About', () => _showAbout(context)),
          const SizedBox(height: 16),
          ListTile(
            leading: const Icon(Icons.delete_forever_outlined, color: Color(0xFFFF8A80)),
            title: const Text('Delete all my data', style: TextStyle(color: Color(0xFFFF8A80))),
            onTap: () => _confirmDelete(context),
          ),
          const SizedBox(height: 24),
          const Center(
            child: Text(AppConfig.copyright, style: TextStyle(fontSize: 12, color: RP.muted)),
          ),
        ],
      ),
    );
  }

  Widget _tile(BuildContext context, IconData icon, String title, VoidCallback onTap) => ListTile(
        leading: Icon(icon, color: RP.amber),
        title: Text(title),
        trailing: const Icon(Icons.chevron_right, color: RP.muted),
        onTap: onTap,
      );

  void _showPrivacy(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: RP.surface,
        title: const Text('Your data stays on your phone'),
        content: const Text(
          '• No account, no sign-in.\n'
          '• Check-ins, buddies and your safety plan are stored encrypted on this device only.\n'
          '• No ads, no tracking, no analytics on your health information.\n'
          '• Calls and texts go through your phone\'s own apps.\n'
          '• You can delete everything at any time in Settings.',
          style: TextStyle(height: 1.5),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('OK'))],
      ),
    );
  }

  void _showAbout(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: AppConfig.appName,
      applicationVersion: AppConfig.version,
      // Replace with your logo asset once added to pubspec.yaml:
      // applicationIcon: Image.asset('assets/images/vtech_logo.png', width: 48),
      applicationIcon: const Icon(Icons.flag_outlined, color: RP.amber, size: 40),
      applicationLegalese: '${AppConfig.copyright}\n\n'
          '${AppConfig.appName} is a wellness and support tool. It does not diagnose or treat any '
          'condition and is not a substitute for professional care or emergency services. '
          'Not affiliated with or endorsed by the U.S. Department of Veterans Affairs.\n\n'
          'Veterans Crisis Line: dial 988 then press 1, or text 838255. In an emergency, call 911.',
    );
  }
}
