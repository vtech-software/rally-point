/// Mood scale used by the daily check-in.
enum Mood { rough, low, okay, good, strong }

extension MoodLabel on Mood {
  String get label => const ['Rough', 'Low', 'Okay', 'Good', 'Strong'][index];
  int get score => index + 1; // 1..5
}

class CheckIn {
  final String day; // yyyy-MM-dd (local)
  final Mood mood;
  final double sleepHours;
  final int stress; // 1..5

  const CheckIn({
    required this.day,
    required this.mood,
    required this.sleepHours,
    required this.stress,
  });

  Map<String, Object?> toMap() => {
        'day': day,
        'mood': mood.index,
        'sleep_hours': sleepHours,
        'stress': stress,
      };

  factory CheckIn.fromMap(Map<String, Object?> m) => CheckIn(
        day: m['day'] as String,
        mood: Mood.values[(m['mood'] as int).clamp(0, 4)],
        sleepHours: (m['sleep_hours'] as num).toDouble(),
        stress: m['stress'] as int,
      );
}

class Buddy {
  final int? id;
  final String name;
  final String phone;

  const Buddy({this.id, required this.name, required this.phone});

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'name': name,
        'phone': phone,
      };

  factory Buddy.fromMap(Map<String, Object?> m) => Buddy(
        id: m['id'] as int,
        name: m['name'] as String,
        phone: m['phone'] as String,
      );
}

/// Safety plan sections, based on the Stanley-Brown Safety Planning model.
enum PlanSection {
  warningSigns,
  copingSteps,
  distractions,
  helpers,
  professionals,
  safeEnvironment,
  reasons,
}

extension PlanSectionInfo on PlanSection {
  String get title => const [
        'My warning signs',
        'Things I can do on my own',
        'People and places that take my mind off it',
        'People I can ask for help',
        'Professionals and services',
        'Making my surroundings safer',
        'My reasons to keep going',
      ][index];

  String get hint => const [
        'Thoughts, feelings or situations that tell me a hard time is starting',
        'e.g. box breathing, a walk, a cold shower, music',
        'e.g. a friend\'s house, the gym, a coffee shop',
        'Names and numbers of people I trust',
        'Therapist, Vet Center, VA clinic, Veterans Crisis Line (988, press 1)',
        'Steps that put distance between me and anything I could use to hurt myself',
        'People, pets, plans and things that matter to me',
      ][index];
}

class PlanItem {
  final int? id;
  final PlanSection section;
  final String text;

  const PlanItem({this.id, required this.section, required this.text});

  Map<String, Object?> toMap() => {
        if (id != null) 'id': id,
        'section': section.index,
        'text': text,
      };

  factory PlanItem.fromMap(Map<String, Object?> m) => PlanItem(
        id: m['id'] as int,
        section: PlanSection.values[m['section'] as int],
        text: m['text'] as String,
      );
}

String dayKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
