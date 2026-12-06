import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config.dart';
import '../services/launcher.dart';
import '../services/tip_service.dart';
import '../theme.dart';

/// "Support Rally Point" — optional coffee tips. Never shown from Help Now,
/// crisis or check-in flows; only reachable from Settings.
class SupportScreen extends StatefulWidget {
  const SupportScreen({super.key});

  @override
  State<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends State<SupportScreen> {
  @override
  void initState() {
    super.initState();
    final tips = context.read<TipService>();
    if (tips.loading) tips.init();
  }

  @override
  Widget build(BuildContext context) {
    final tips = context.watch<TipService>();
    return Scaffold(
      appBar: AppBar(title: const Text('Support Rally Point')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          const Icon(Icons.coffee_outlined, color: RP.amber, size: 48),
          const SizedBox(height: 12),
          const Text('Buy us a coffee',
              textAlign: TextAlign.center, style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          const Text(
            'Rally Point is 100% free for every veteran, with no ads and no subscriptions. '
            'If it has helped you, a coffee helps keep it that way. Tips are optional and unlock nothing.',
            textAlign: TextAlign.center,
            style: TextStyle(color: RP.muted, fontSize: 15, height: 1.4),
          ),
          const SizedBox(height: 24),
          if (tips.loading)
            const Center(child: CircularProgressIndicator())
          else if (!tips.available || tips.products.isEmpty)
            const Text('Coffee options aren\'t available right now.',
                textAlign: TextAlign.center, style: TextStyle(color: RP.muted))
          else
            for (final p in tips.products)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: OutlinedButton(
                  onPressed: tips.purchasing ? null : () => tips.buy(p),
                  child: Row(
                    children: [
                      Expanded(child: Text(tips.labelFor(p))),
                      Text(p.price, style: const TextStyle(color: RP.amber)),
                    ],
                  ),
                ),
              ),
          if (tips.message != null) ...[
            const SizedBox(height: 12),
            Text(tips.message!, textAlign: TextAlign.center, style: const TextStyle(color: RP.amber)),
          ],
          if (tips.showExternalLinks) ...[
            const SizedBox(height: 24),
            const Divider(),
            const SizedBox(height: 12),
            const Text('Prefer to tip another way?',
                textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            const Text('Opens in your browser. Payments go to ${AppConfig.companyName}.',
                textAlign: TextAlign.center, style: TextStyle(color: RP.muted, fontSize: 13)),
            const SizedBox(height: 12),
            if (AppConfig.paypalBusinessUrl.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: OutlinedButton.icon(
                  onPressed: () => Launcher.web(AppConfig.paypalBusinessUrl),
                  icon: const Icon(Icons.open_in_new, size: 18),
                  label: const Text('Tip via PayPal'),
                ),
              ),
            if (AppConfig.cashAppBusinessUrl.isNotEmpty)
              OutlinedButton.icon(
                onPressed: () => Launcher.web(AppConfig.cashAppBusinessUrl),
                icon: const Icon(Icons.open_in_new, size: 18),
                label: const Text('Tip via Cash App'),
              ),
          ],
        ],
      ),
    );
  }
}
