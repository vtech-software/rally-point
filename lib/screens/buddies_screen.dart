import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/models.dart';
import '../services/launcher.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/crisis.dart';

/// One-tap messages the user can send to a buddy. The phone's messaging app
/// opens with the text filled in; the user still presses send.
const presetMessages = [
  'Rough night. Can you call me?',
  'Having a hard time. Can we talk?',
  'Not doing great today. Just wanted someone to know.',
  'Can you check in on me later?',
];

const _avatarColors = [
  Color(0xFF3B5A4A),
  Color(0xFF3E4F6B),
  Color(0xFF5C4A3A),
  Color(0xFF4F3E5C),
  Color(0xFF3A5658),
];

class BuddiesScreen extends StatelessWidget {
  const BuddiesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return Scaffold(
      appBar: AppBar(title: const Text('Battle buddies'), actions: const [CrisisAction()]),
      floatingActionButton: state.buddies.length < AppState.maxBuddies
          ? FloatingActionButton.extended(
              onPressed: () => showBuddyEditor(context),
              icon: const Icon(Icons.person_add_alt_1),
              label: const Text('Add buddy'),
            )
          : null,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 100),
        children: [
          const Text(
            'Pick up to 5 people you trust. When it gets rough, you can reach them in one tap. '
            'Their names and numbers stay on this phone.',
            style: TextStyle(color: RP.muted, fontSize: 15, height: 1.4),
          ),
          const SizedBox(height: 16),
          if (state.buddies.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Text('No buddies yet. Tap "Add buddy" to add someone.',
                    style: TextStyle(color: RP.muted)),
              ),
            ),
          for (var i = 0; i < state.buddies.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  leading: CircleAvatar(
                    backgroundColor: _avatarColors[i % _avatarColors.length],
                    foregroundColor: RP.text,
                    child: Text(state.buddies[i].initials,
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                  ),
                  title: Text(state.buddies[i].name),
                  subtitle: Text(state.buddies[i].phone, style: const TextStyle(color: RP.muted)),
                  onTap: () => showBuddyActions(context, state.buddies[i]),
                  trailing: IconButton(
                    tooltip: 'Edit',
                    icon: const Icon(Icons.edit_outlined, color: RP.muted),
                    onPressed: () => showBuddyEditor(context, existing: state.buddies[i]),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Compact tile used on the home screen.
class BuddyTile extends StatelessWidget {
  final Buddy buddy;
  const BuddyTile({super.key, required this.buddy});

  @override
  Widget build(BuildContext context) {
    final state = context.read<AppState>();
    final i = state.buddies.indexWhere((b) => b.id == buddy.id);
    return SizedBox(
      width: 104,
      child: Material(
        color: RP.surface,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => showBuddyActions(context, buddy),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: _avatarColors[(i < 0 ? 0 : i) % _avatarColors.length],
                  foregroundColor: RP.text,
                  child: Text(buddy.initials, style: const TextStyle(fontWeight: FontWeight.w700)),
                ),
                const SizedBox(height: 6),
                Text(buddy.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                const Text('Check in', style: TextStyle(fontSize: 12, color: RP.muted)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Call or text a buddy, with preset messages.
Future<void> showBuddyActions(BuildContext context, Buddy buddy) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: RP.bg,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Reach ${buddy.name}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: () => Launcher.call(buddy.phone),
              icon: const Icon(Icons.phone),
              label: const Text('Call'),
            ),
            const SizedBox(height: 14),
            const Text('Or send a quick text', style: TextStyle(color: RP.muted)),
            const SizedBox(height: 8),
            for (final msg in presetMessages)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(alignment: Alignment.centerLeft),
                  onPressed: () => Launcher.text(buddy.phone, body: msg),
                  child: Text(msg, style: const TextStyle(fontWeight: FontWeight.w500)),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

/// Pick which buddy to reach (used from Help Now).
Future<void> showBuddyPicker(BuildContext context) {
  final buddies = context.read<AppState>().buddies;
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: RP.bg,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Who do you want to reach?',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            if (buddies.isEmpty) ...[
              const Text('You haven\'t added any buddies yet.', style: TextStyle(color: RP.muted)),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () {
                  Navigator.of(ctx).pop();
                  showBuddyEditor(context);
                },
                child: const Text('Add a buddy'),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () {
                  Navigator.of(ctx).pop();
                  showCrisisSheet(context);
                },
                child: const Text('Talk to a Crisis Line responder'),
              ),
            ],
            for (final b in buddies)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    showBuddyActions(context, b);
                  },
                  child: Text(b.name),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

/// Add or edit a buddy. Entered manually so the app never needs access to
/// the phone's whole contact list.
Future<void> showBuddyEditor(BuildContext context, {Buddy? existing}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: RP.bg,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _BuddyEditor(existing: existing),
  );
}

class _BuddyEditor extends StatefulWidget {
  final Buddy? existing;
  const _BuddyEditor({this.existing});

  @override
  State<_BuddyEditor> createState() => _BuddyEditorState();
}

class _BuddyEditorState extends State<_BuddyEditor> {
  late final _name = TextEditingController(text: widget.existing?.name ?? '');
  late final _phone = TextEditingController(text: widget.existing?.phone ?? '');
  final _form = GlobalKey<FormState>();

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final state = context.read<AppState>();
    final b = Buddy(id: widget.existing?.id, name: _name.text.trim(), phone: _phone.text.trim());
    if (widget.existing == null) {
      await state.addBuddy(b);
    } else {
      await state.updateBuddy(b);
    }
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    await context.read<AppState>().removeBuddy(widget.existing!);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _form,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(widget.existing == null ? 'Add a battle buddy' : 'Edit buddy',
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _name,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(labelText: 'Name'),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter a name' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'Phone number'),
                  validator: (v) {
                    final digits = (v ?? '').replaceAll(RegExp(r'[^0-9]'), '');
                    return digits.length < 7 ? 'Enter a valid phone number' : null;
                  },
                ),
                const SizedBox(height: 16),
                FilledButton(onPressed: _save, child: const Text('Save')),
                if (widget.existing != null) ...[
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: _delete,
                    child: const Text('Remove buddy', style: TextStyle(color: Color(0xFFFF8A80))),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
