import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_sqlcipher/sqflite.dart';

/// Opens the encrypted on-device database. The encryption key is generated
/// once and kept in the platform keystore (iOS Keychain / Android Keystore).
/// Nothing in this database ever leaves the device.
class AppDatabase {
  static const _keyName = 'rp_db_key_v1';
  static const _fileName = 'rally_point.db';
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  static Future<Database> open() async {
    final key = await _getOrCreateKey();
    final dir = await getDatabasesPath();
    return openDatabase(
      p.join(dir, _fileName),
      password: key,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE checkins (
            day TEXT PRIMARY KEY,
            mood INTEGER NOT NULL,
            sleep_hours REAL NOT NULL,
            stress INTEGER NOT NULL
          )''');
        await db.execute('''
          CREATE TABLE buddies (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            phone TEXT NOT NULL
          )''');
        await db.execute('''
          CREATE TABLE plan_items (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            section INTEGER NOT NULL,
            text TEXT NOT NULL
          )''');
        await db.execute('''
          CREATE TABLE session_ratings (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            at TEXT NOT NULL,
            technique TEXT NOT NULL,
            rating INTEGER NOT NULL
          )''');
        await db.execute('''
          CREATE TABLE settings (
            k TEXT PRIMARY KEY,
            v TEXT NOT NULL
          )''');
      },
    );
  }

  /// Deletes the database file and its key. Used by "Delete all my data".
  static Future<void> wipe(Database db) async {
    final path = db.path;
    await db.close();
    await deleteDatabase(path);
    await _storage.delete(key: _keyName);
  }

  static Future<String> _getOrCreateKey() async {
    final existing = await _storage.read(key: _keyName);
    if (existing != null && existing.isNotEmpty) return existing;
    final rnd = Random.secure();
    final bytes = List<int>.generate(32, (_) => rnd.nextInt(256));
    final key = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    await _storage.write(key: _keyName, value: key);
    return key;
  }
}
