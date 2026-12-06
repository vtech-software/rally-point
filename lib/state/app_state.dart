import 'package:flutter/foundation.dart';
import 'package:sqflite_sqlcipher/sqflite.dart';

import '../data/database.dart';
import '../data/models.dart';

/// Single source of truth for the app. Everything is stored on-device.
class AppState extends ChangeNotifier {
  static const maxBuddies = 5;

  Database? _db;
  bool _ready = false;
  bool get ready => _ready;

  bool onboarded = false;
  List<Buddy> buddies = [];
  List<CheckIn> checkIns = []; // newest first, last 60 days
  List<PlanItem> planItems = [];

  Database get db => _db!;

  Future<void> init() async {
    _db = await AppDatabase.open();
    await _loadAll();
    _ready = true;
    notifyListeners();
  }

  Future<void> _loadAll() async {
    final s = await db.query('settings', where: 'k = ?', whereArgs: ['onboarded']);
    onboarded = s.isNotEmpty && s.first['v'] == '1';
    buddies = (await db.query('buddies', orderBy: 'id')).map(Buddy.fromMap).toList();
    checkIns = (await db.query('checkins', orderBy: 'day DESC', limit: 60))
        .map(CheckIn.fromMap)
        .toList();
    planItems = (await db.query('plan_items', orderBy: 'section, id'))
        .map(PlanItem.fromMap)
        .toList();
  }

  // ---------- Onboarding ----------
  Future<void> completeOnboarding() async {
    await db.insert('settings', {'k': 'onboarded', 'v': '1'},
        conflictAlgorithm: ConflictAlgorithm.replace);
    onboarded = true;
    notifyListeners();
  }

  // ---------- Check-ins ----------
  CheckIn? get todayCheckIn {
    final today = dayKey(DateTime.now());
    for (final c in checkIns) {
      if (c.day == today) return c;
    }
    return null;
  }

  Future<void> saveCheckIn(CheckIn c) async {
    await db.insert('checkins', c.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
    checkIns.removeWhere((x) => x.day == c.day);
    checkIns.insert(0, c);
    checkIns.sort((a, b) => b.day.compareTo(a.day));
    notifyListeners();
  }

  /// Consecutive days with a check-in, ending today or yesterday.
  int get streak {
    final days = checkIns.map((c) => c.day).toSet();
    var d = DateTime.now();
    if (!days.contains(dayKey(d))) d = d.subtract(const Duration(days: 1));
    var count = 0;
    while (days.contains(dayKey(d))) {
      count++;
      d = d.subtract(const Duration(days: 1));
    }
    return count;
  }

  /// Tier-2 escalation: three most recent consecutive days logged as Rough.
  bool get roughStretch {
    if (checkIns.length < 3) return false;
    final recent = checkIns.take(3).toList();
    final now = DateTime.now();
    final expected = [0, 1, 2].map((i) => dayKey(now.subtract(Duration(days: i)))).toList();
    final expectedYesterday =
        [1, 2, 3].map((i) => dayKey(now.subtract(Duration(days: i)))).toList();
    final daysMatch = _listEq(recent.map((c) => c.day).toList(), expected) ||
        _listEq(recent.map((c) => c.day).toList(), expectedYesterday);
    return daysMatch && recent.every((c) => c.mood == Mood.rough);
  }

  bool _listEq(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  // ---------- Buddies ----------
  Future<void> addBuddy(Buddy b) async {
    if (buddies.length >= maxBuddies) return;
    final id = await db.insert('buddies', b.toMap());
    buddies.add(Buddy(id: id, name: b.name, phone: b.phone));
    notifyListeners();
  }

  Future<void> updateBuddy(Buddy b) async {
    await db.update('buddies', b.toMap(), where: 'id = ?', whereArgs: [b.id]);
    final i = buddies.indexWhere((x) => x.id == b.id);
    if (i >= 0) buddies[i] = b;
    notifyListeners();
  }

  Future<void> removeBuddy(Buddy b) async {
    await db.delete('buddies', where: 'id = ?', whereArgs: [b.id]);
    buddies.removeWhere((x) => x.id == b.id);
    notifyListeners();
  }

  // ---------- Safety plan ----------
  List<PlanItem> planFor(PlanSection s) => planItems.where((i) => i.section == s).toList();

  bool get hasSafetyPlan => planItems.isNotEmpty;

  Future<void> addPlanItem(PlanSection s, String text) async {
    final id = await db.insert('plan_items', PlanItem(section: s, text: text).toMap());
    planItems.add(PlanItem(id: id, section: s, text: text));
    notifyListeners();
  }

  Future<void> removePlanItem(PlanItem item) async {
    await db.delete('plan_items', where: 'id = ?', whereArgs: [item.id]);
    planItems.removeWhere((x) => x.id == item.id);
    notifyListeners();
  }

  // ---------- Help Now ratings (on-device metric) ----------
  Future<void> rateSession(String technique, int rating) async {
    await db.insert('session_ratings', {
      'at': DateTime.now().toIso8601String(),
      'technique': technique,
      'rating': rating,
    });
  }

  /// Share of Help Now sessions rated "a bit" or "a lot" calmer (rating >= 1).
  Future<double?> calmerRate() async {
    final rows = await db.rawQuery(
        'SELECT COUNT(*) AS n, SUM(CASE WHEN rating >= 1 THEN 1 ELSE 0 END) AS calmer FROM session_ratings');
    final n = (rows.first['n'] as int?) ?? 0;
    if (n == 0) return null;
    return ((rows.first['calmer'] as int?) ?? 0) / n;
  }

  // ---------- Delete everything ----------
  Future<void> deleteAllData() async {
    await AppDatabase.wipe(db);
    _db = await AppDatabase.open();
    await _loadAll();
    notifyListeners();
  }
}
