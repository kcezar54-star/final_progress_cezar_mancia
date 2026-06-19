import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import '../models/user_profile.dart';

const _userPrefsKey = 'evaporation_monitor_users';
const _rememberedEmailKey = 'evaporation_monitor_remembered_email';
const _rememberedPasswordKey = 'evaporation_monitor_remembered_password';

class UserDatabase {
  static final UserDatabase instance = UserDatabase._internal();
  Database? _database;

  UserDatabase._internal();

  Future<Database> get database async {
    if (kIsWeb) {
      throw UnsupportedError('Database factory is not available on web.');
    }
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'evaporation_monitor.db');

    return openDatabase(
      path,
      version: 2,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE users(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            email TEXT NOT NULL UNIQUE,
            password TEXT NOT NULL,
            station_name TEXT NOT NULL,
            latitude REAL NOT NULL,
            longitude REAL NOT NULL,
            unit_preference TEXT NOT NULL,
            prediction_model TEXT NOT NULL,
            radiation_method TEXT NOT NULL,
            api_key TEXT NOT NULL,
            update_interval TEXT NOT NULL,
            created_at TEXT NOT NULL
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          final columns = await db.rawQuery('PRAGMA table_info(users)');
          final columnNames = columns.map((row) => row['name'] as String).toSet();
          if (!columnNames.contains('api_key')) {
            await db.execute("ALTER TABLE users ADD COLUMN api_key TEXT NOT NULL DEFAULT ''");
          }
          if (!columnNames.contains('update_interval')) {
            await db.execute("ALTER TABLE users ADD COLUMN update_interval TEXT NOT NULL DEFAULT 'Daily'");
          }
        }
      },
    );
  }

  Future<List<Map<String, dynamic>>> _loadWebUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_userPrefsKey);
    if (jsonString == null || jsonString.isEmpty) {
      return [];
    }
    final List<dynamic> decoded = jsonDecode(jsonString);
    return decoded.cast<Map<String, dynamic>>();
  }

  Future<void> _saveWebUsers(List<Map<String, dynamic>> users) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userPrefsKey, jsonEncode(users));
  }

  Future<Map<String, String>?> loadRememberedCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    final email = prefs.getString(_rememberedEmailKey);
    final password = prefs.getString(_rememberedPasswordKey);
    if (email == null || password == null) {
      return null;
    }
    return {
      'email': email,
      'password': password,
    };
  }

  Future<void> saveRememberedCredentials(String email, String password) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_rememberedEmailKey, email);
    await prefs.setString(_rememberedPasswordKey, password);
  }

  Future<void> clearRememberedCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_rememberedEmailKey);
    await prefs.remove(_rememberedPasswordKey);
  }

  Future<UserProfile> registerUser(UserProfile profile) async {
    if (kIsWeb) {
      final users = await _loadWebUsers();
      if (users.any((user) => user['email'] == profile.email)) {
        throw Exception('An account already exists with that email.');
      }
      var nextId = 1;
      for (final user in users) {
        final value = user['id'];
        if (value is int) {
          nextId = max(nextId, value + 1);
        } else if (value is String) {
          final parsed = int.tryParse(value);
          if (parsed != null) nextId = max(nextId, parsed + 1);
        }
      }
      final newUser = UserProfile(
        id: nextId,
        name: profile.name,
        email: profile.email,
        password: profile.password,
        stationName: profile.stationName,
        latitude: profile.latitude,
        longitude: profile.longitude,
        predictionModel: profile.predictionModel,
        apiKey: profile.apiKey,
        updateInterval: profile.updateInterval,
        createdAt: profile.createdAt,
      );
      users.add(newUser.toMap());
      await _saveWebUsers(users);
      return newUser;
    }

    final db = await database;
    final id = await db.insert('users', profile.toMap());
    return UserProfile(
      id: id,
      name: profile.name,
      email: profile.email,
      password: profile.password,
      stationName: profile.stationName,
      latitude: profile.latitude,
      longitude: profile.longitude,
      predictionModel: profile.predictionModel,
      apiKey: profile.apiKey,
      updateInterval: profile.updateInterval,
      createdAt: profile.createdAt,
    );
  }

  Future<UserProfile?> loginUser(String email, String password) async {
    if (kIsWeb) {
      final users = await _loadWebUsers();
      final result = users.firstWhere(
        (user) => user['email'] == email && user['password'] == password,
        orElse: () => {},
      );
      if (result.isEmpty) return null;
      return UserProfile.fromMap(result);
    }

    final db = await database;
    final result = await db.query(
      'users',
      where: 'email = ? AND password = ?',
      whereArgs: [email.trim(), password.trim()],
      limit: 1,
    );
    if (result.isEmpty) {
      return null;
    }
    return UserProfile.fromMap(result.first);
  }

  Future<UserProfile?> getUserByEmail(String email) async {
    if (kIsWeb) {
      final users = await _loadWebUsers();
      final result = users.firstWhere(
        (user) => user['email'] == email,
        orElse: () => {},
      );
      if (result.isEmpty) return null;
      return UserProfile.fromMap(result);
    }

    final db = await database;
    final result = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email.trim()],
      limit: 1,
    );
    if (result.isEmpty) return null;
    return UserProfile.fromMap(result.first);
  }

  Future<void> updateUser(UserProfile profile) async {
    if (kIsWeb) {
      final users = await _loadWebUsers();
      final index = users.indexWhere((user) => user['email'] == profile.email);
      if (index >= 0) {
        users[index] = profile.toMap();
        users[index]['id'] = profile.id;
        await _saveWebUsers(users);
      }
      return;
    }

    final db = await database;
    await db.update(
      'users',
      profile.toMap(),
      where: 'email = ?',
      whereArgs: [profile.email],
    );
  }

  Future close() async {
    final db = await database;
    await db.close();
    _database = null;
  }
}
