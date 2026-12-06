import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/crisis.dart';
import 'buddies_screen.dart';
import 'safety_plan_screen.dart';

enum Technique { breathe, ground, release }

extension on Technique {
  String get label => const ['Breathe', 'Ground', 'Release'][index];
}

/// Tier 1: in-the-moment self-regulation. Opens straight into box breathing.
class HelpNowScreen extends StatefulWidget {
  final Technique initial;
  const HelpNowScreen({super.key, this.initial = Technique.breathe});

  @override
  State<HelpNowScreen> createState() => _HelpNowScreenState();
}

class _HelpNowScreenState extends State<HelpNowScreen> {
  late Technique _technique = widget.initial;
  bool _finished = false;

  void _select(Technique t) => setState(() {
        _technique = t;
        _finished = false;
      });

  void _finish() => setState(() => _finished = true);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  IconButton.filledTonal(
                    tooltip: 'Close',
                    style: IconButton.styleFrom(backgroundColor: RP.surface, foregroundColor: RP.muted),
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const Expanded(
                    child: Text('HELP NOW',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: RP.amber, fontWeight: FontWeight.w800, letterSpacing: 2, fontSize: 14)),
                  ),
                  const CrisisAction(),
                ],
              ),
              const SizedBox(height: 12),
              const Text('You\'re safe right now.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              const Text('Let\'s slow things down together.',
                  textAlign: TextAlign.center, style: TextStyle(fontSize: 17, color: RP.muted)),
              const SizedBox(height: 16),
              SegmentedButton<Technique>(
                segments: [
                  for (final t in Technique.values) ButtonSegment(value: t, label: Text(t.label)),
                ],
                selected: {_technique},
                showSelectedIcon: false,
                onSelectionChanged: (s) => _select(s.first),
                style: SegmentedButton.styleFrom(
                  backgroundColor: RP.surface,
                  foregroundColor: RP.muted,
                  selectedBackgroundColor: RP.amber,
                  selectedForegroundColor: RP.bg,
                  side: const BorderSide(color: RP.border),
                  minimumSize: const Size(0, 46),
                ),
              ),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  child: KeyedSubtree(
                    key: ValueKey('${_technique.name}-$_finished'),
                    child: _FitCenter(
                      child: _finished
                          ? _FinishView(technique: _technique)
                          : switch (_technique) {
                              Technique.breathe => _BreatheView(onDone: _finish),
                              Technique.ground => _GroundView(onDone: _finish),
                              Technique.release => _ReleaseView(onDone: _finish),
                            },
                    ),
                  ),
                ),
              ),
              const _StillFeelingIt(),
            ],
          ),
        ),
      ),
    );
  }
}

/// Centers content vertically, and scrolls instead of overflowing on small phones.
class _FitCenter extends StatelessWidget {
  final Widget child;
  const _FitCenter({required this.child});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) => SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: (c.maxHeight - 24).clamp(0.0, double.infinity)),
          child: Center(child: child),
        ),
      ),
    );
  }
}

// ---------------- Box breathing ----------------

class _BreatheView extends StatefulWidget {
  final VoidCallback onDone;
  const _BreatheView({super.key, required this.onDone});

  @override
  State<_BreatheView> createState() => _BreatheViewState();
}

class _BreatheViewState extends State<_BreatheView> with SingleTickerProviderStateMixin {
  static const rounds = 4;
  static const phaseSeconds = 4;
  static const phases = ['Breathe in', 'Hold', 'Breathe out', 'Hold'];

  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: phaseSeconds * 4),
  );
  int _round = 1;
  int _lastPhase = -1;

  @override
  void initState() {
    super.initState();
    _c.addListener(_tick);
    _c.addStatusListener((s) {
      if (s == AnimationStatus.completed) {
        if (_round >= rounds) {
          widget.onDone();
        } else {
          setState(() => _round++);
          _c.forward(from: 0);
        }
      }
    });
    _c.forward();
  }

  void _tick() {
    final phase = (_c.value * 4).floor().clamp(0, 3);
    if (phase != _lastPhase) {
      _lastPhase = phase;
      HapticFeedback.lightImpact();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        final v = _c.value * 4;
        final phase = v.floor().clamp(0, 3);
        final t = v - phase; // 0..1 within phase
        final count = phaseSeconds - (t * phaseSeconds).floor();
        final scale = switch (phase) {
          0 => 0.6 + 0.4 * Curves.easeInOut.transform(t),
          1 => 1.0,
          2 => 1.0 - 0.4 * Curves.easeInOut.transform(t),
          _ => 0.6,
        };
        // Dot travels around the square: top, right, bottom, left edges.
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 240,
              height: 240,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 220,
                    height: 220,
                    decoration: BoxDecoration(
                      border: Border.all(color: RP.border, width: 3),
                      borderRadius: BorderRadius.circular(28),
                    ),
                  ),
                  Positioned(
                    left: _dotPos(phase, t).dx,
                    top: _dotPos(phase, t).dy,
                    child: Container(
                      width: 18,
                      height: 18,
                      decoration: const BoxDecoration(color: RP.amber, shape: BoxShape.circle),
                    ),
                  ),
                  Transform.scale(
                    scale: scale,
                    child: Container(
                      width: 170,
                      height: 170,
                      decoration: BoxDecoration(
                        color: RP.amberTint,
                        shape: BoxShape.circle,
                        border: Border.all(color: RP.amber, width: 2),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(phases[phase],
                              style: const TextStyle(
                                  color: RP.amber, fontSize: 17, fontWeight: FontWeight.w600)),
                          Text('$count',
                              style: const TextStyle(fontSize: 54, fontWeight: FontWeight.w800, height: 1.1)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Text('Box breathing · In 4 · Hold 4 · Out 4 · Hold 4\nRound $_round of $rounds',
                textAlign: TextAlign.center, style: const TextStyle(color: RP.muted, fontSize: 15)),
          ],
        );
      },
    );
  }

  // The square is 220 px inside a 240 px box (10 px inset); dot is 18 px.
  Offset _dotPos(int phase, double t) {
    const start = 10.0 - 9;
    const len = 220.0;
    return switch (phase) {
      0 => Offset(start + len * t, start),
      1 => Offset(start + len, start + len * t),
      2 => Offset(start + len * (1 - t), start + len),
      _ => Offset(start, start + len * (1 - t)),
    };
  }
}

// ---------------- 5-4-3-2-1 grounding ----------------

class _GroundView extends StatefulWidget {
  final VoidCallback onDone;
  const _GroundView({super.key, required this.onDone});

  @override
  State<_GroundView> createState() => _GroundViewState();
}

class _GroundViewState extends State<_GroundView> {
  static const steps = [
    (5, 'things you can see'),
    (4, 'things you can touch'),
    (3, 'things you can hear'),
    (2, 'things you can smell'),
    (1, 'thing you can taste'),
  ];
  int _step = 0;

  void _next() {
    HapticFeedback.selectionClick();
    if (_step >= steps.length - 1) {
      widget.onDone();
    } else {
      setState(() => _step++);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('Look around you and name, out loud or in your head:',
            textAlign: TextAlign.center, style: TextStyle(color: RP.muted, fontSize: 15)),
        const SizedBox(height: 12),
        for (var i = 0; i < steps.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 200),
              opacity: i < _step ? 0.5 : 1,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: i == _step ? RP.amberTint : RP.surface,
                  border: Border.all(color: i == _step ? RP.amber : Colors.transparent),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 30,
                      child: Text('${steps[i].$1}',
                          style: const TextStyle(color: RP.amber, fontSize: 26, fontWeight: FontWeight.w800)),
                    ),
                    Expanded(child: Text(steps[i].$2, style: const TextStyle(fontSize: 17))),
                    if (i < _step) const Icon(Icons.check, color: RP.muted),
                  ],
                ),
              ),
            ),
          ),
        const SizedBox(height: 8),
        FilledButton(
          onPressed: _next,
          child: Text(_step >= steps.length - 1 ? 'Done' : 'Got them, next'),
        ),
      ],
    );
  }
}

// ---------------- Progressive muscle release ----------------

class _ReleaseView extends StatefulWidget {
  final VoidCallback onDone;
  const _ReleaseView({super.key, required this.onDone});

  @override
  State<_ReleaseView> createState() => _ReleaseViewState();
}

class _ReleaseViewState extends State<_ReleaseView> {
  static const tenseSeconds = 5;
  static const releaseSeconds = 10;
  static const groups = [
    ('Hands', 'Make tight fists.'),
    ('Arms', 'Bend your elbows and tighten your arms.'),
    ('Shoulders', 'Pull your shoulders up toward your ears.'),
    ('Jaw', 'Clench your jaw and scrunch your face.'),
    ('Chest', 'Take a deep breath and hold your chest tight.'),
    ('Legs', 'Press your thighs together and tighten your legs.'),
    ('Feet', 'Curl your toes down hard.'),
  ];

  int _group = 0;
  bool _tensing = true;
  int _left = tenseSeconds;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    if (!mounted) return;
    setState(() {
      _left--;
      if (_left > 0) return;
      HapticFeedback.mediumImpact();
      if (_tensing) {
        _tensing = false;
        _left = releaseSeconds;
      } else if (_group < groups.length - 1) {
        _group++;
        _tensing = true;
        _left = tenseSeconds;
      } else {
        _timer?.cancel();
        WidgetsBinding.instance.addPostFrameCallback((_) => widget.onDone());
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final (name, cue) = groups[_group];
    final progress = (_group + (_tensing ? 0 : 0.5)) / groups.length;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(name, style: const TextStyle(color: RP.amber, fontSize: 26, fontWeight: FontWeight.w800)),
        const SizedBox(height: 14),
        Text(
          _tensing ? '$cue Hold it tight…' : 'Now let it go. Notice how it feels to relax.',
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 19, height: 1.4),
        ),
        const SizedBox(height: 16),
        Text('$_left', style: const TextStyle(fontSize: 48, fontWeight: FontWeight.w800)),
        const SizedBox(height: 16),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 8,
            backgroundColor: RP.border,
            color: RP.amber,
          ),
        ),
        const SizedBox(height: 10),
        Text('Step ${_group + 1} of ${groups.length}',
            style: const TextStyle(color: RP.muted, fontSize: 14)),
      ],
    );
  }
}

// ---------------- Finish + rating ----------------

class _FinishView extends StatefulWidget {
  final Technique technique;
  const _FinishView({super.key, required this.technique});

  @override
  State<_FinishView> createState() => _FinishViewState();
}

class _FinishViewState extends State<_FinishView> {
  bool _rated = false;

  Future<void> _rate(int r) async {
    await context.read<AppState>().rateSession(widget.technique.name, r);
    setState(() => _rated = true);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Icon(Icons.check_circle_outline, color: RP.amber, size: 48),
        const SizedBox(height: 12),
        Text(_rated ? 'Thanks. Keep going at your own pace.' : 'How do you feel now?',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
        const SizedBox(height: 16),
        if (!_rated) ...[
          OutlinedButton(onPressed: () => _rate(0), child: const Text('About the same')),
          const SizedBox(height: 8),
          OutlinedButton(onPressed: () => _rate(1), child: const Text('A bit calmer')),
          const SizedBox(height: 8),
          OutlinedButton(onPressed: () => _rate(2), child: const Text('A lot calmer')),
        ] else if (context.watch<AppState>().hasSafetyPlan)
          OutlinedButton.icon(
            icon: const Icon(Icons.shield_outlined),
            label: const Text('Open my safety plan'),
            onPressed: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => const SafetyPlanScreen())),
          ),
      ],
    );
  }
}

/// Always-visible Tier 2 / Tier 3 escalation under every exercise.
class _StillFeelingIt extends StatelessWidget {
  const _StillFeelingIt();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('Still feeling it? You don\'t have to do this alone.',
            textAlign: TextAlign.center, style: TextStyle(color: RP.muted, fontSize: 14)),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => showBuddyPicker(context),
          icon: const Icon(Icons.group_outlined, color: RP.amber),
          label: const Text('Reach a battle buddy'),
        ),
        const SizedBox(height: 8),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: RP.text, minimumSize: const Size(48, 60)),
          onPressed: () => showCrisisSheet(context),
          child: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Talk to someone now', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
              Text('Veterans Crisis Line · 988, then press 1',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
            ],
          ),
        ),
      ],
    );
  }
}
