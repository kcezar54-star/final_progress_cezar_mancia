import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import '../models/historical_record.dart';

class HistoryDatabase {
  static final HistoryDatabase instance = HistoryDatabase._internal();
  Database? _database;

  HistoryDatabase._internal();

  Future<Database> get database async {
    if (kIsWeb) {
      throw UnsupportedError('History database is not available on web.');
    }
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'evaporation_monitor_history.db');

    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE history(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            timestamp TEXT NOT NULL,
            station_name TEXT NOT NULL,
            api_source TEXT NOT NULL,
            latitude REAL NOT NULL,
            longitude REAL NOT NULL,
            current_temp REAL NOT NULL,
            current_humidity REAL NOT NULL,
            current_wind_speed REAL NOT NULL,
            current_solar_radiation REAL NOT NULL,
            current_pressure REAL NOT NULL,
            todays_et0 REAL NOT NULL,
            seven_day_prediction_total REAL NOT NULL,
            average_temp REAL NOT NULL
          )
        ''');
      },
    );
  }

  Future<void> insertRecord(HistoricalRecord record) async {
    if (kIsWeb) {
      await _insertWebRecord(record);
      return;
    }
    final db = await database;
    await db.insert('history', record.toMap());
  }

  Future<List<HistoricalRecord>> fetchRecentRecords({int limit = 100}) async {
    if (kIsWeb) {
      return _fetchWebRecords(limit: limit);
    }
    final db = await database;
    final records = await db.query(
      'history',
      orderBy: 'timestamp DESC',
      limit: limit,
    );
    return records.map((row) => HistoricalRecord.fromMap(row)).toList();
  }

  Future<List<HistoricalRecord>> getAllRecords() async {
    if (kIsWeb) {
      return _fetchWebRecords(limit: null);
    }
    final db = await database;
    final records = await db.query(
      'history',
      orderBy: 'timestamp DESC',
    );
    return records.map((row) => HistoricalRecord.fromMap(row)).toList();
  }

  Future<void> _insertWebRecord(HistoricalRecord record) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('evaporation_history') ?? '[]';
    final saved = jsonDecode(raw) as List<dynamic>;
    saved.insert(0, record.toMap());
    if (saved.length > 200) saved.removeRange(200, saved.length);
    await prefs.setString('evaporation_history', jsonEncode(saved));
  }

  Future<List<HistoricalRecord>> _fetchWebRecords({int? limit}) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('evaporation_history') ?? '[]';
    final saved = jsonDecode(raw) as List<dynamic>;
    final records = saved
        .cast<Map<String, dynamic>>()
        .map((map) => HistoricalRecord.fromMap(map))
        .toList();
    if (limit != null) {
      return records.take(limit).toList();
    }
    return records;
  }

  Future<void> clearHistory() async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('evaporation_history');
      return;
    }
    final db = await database;
    await db.delete('history');
  }
}
