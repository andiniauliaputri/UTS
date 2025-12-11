import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'dart:async';

class PrayerHistory {
  final int? id;
  final String date;
  final String prayerType;
  final bool isCompleted;
  final String? completedTime;
  final String? note;

  PrayerHistory({
    this.id,
    required this.date,
    required this.prayerType,
    this.isCompleted = false,
    this.completedTime,
    this.note,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': date,
      'prayerType': prayerType,
      'isCompleted': isCompleted ? 1 : 0,
      'completedTime': completedTime,
      'note': note,
    };
  }

  factory PrayerHistory.fromMap(Map<String, dynamic> map) {
    return PrayerHistory(
      id: map['id'],
      date: map['date'],
      prayerType: map['prayerType'],
      isCompleted: map['isCompleted'] == 1,
      completedTime: map['completedTime'],
      note: map['note'],
    );
  }
}

class PrayerHistoryDatabase {
  static final PrayerHistoryDatabase instance = PrayerHistoryDatabase._init();
  static Database? _database;

  PrayerHistoryDatabase._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('prayer_history.db');
    return _database!;
  }

  Future<Database> _initDB(String path) async {
    final dbPath = await getDatabasesPath();
    final pathWithDb = join(dbPath, path);
    return await openDatabase(pathWithDb, version: 2, onCreate: _onCreate, onUpgrade: _onUpgrade);
  }

  Future _onCreate(Database db, int version) async {
    await db.execute('''
    CREATE TABLE prayer_history(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      date TEXT NOT NULL,
      prayerType TEXT NOT NULL,
      isCompleted INTEGER DEFAULT 0,
      completedTime TEXT,
      note TEXT
    )
    ''');
  }

  Future _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('ALTER TABLE prayer_history ADD COLUMN isCompleted INTEGER DEFAULT 0');
      await db.execute('ALTER TABLE prayer_history ADD COLUMN completedTime TEXT');
      await db.execute('ALTER TABLE prayer_history ADD COLUMN note TEXT');
    }
  }

  // CRUD Operations
  Future<int> addPrayerHistory(PrayerHistory history) async {
    final db = await instance.database;
    return await db.insert('prayer_history', history.toMap());
  }

  Future<List<PrayerHistory>> getPrayerHistory() async {
    final db = await instance.database;
    final result = await db.query('prayer_history', orderBy: 'date DESC, id DESC');
    return result.map((json) => PrayerHistory.fromMap(json)).toList();
  }

  // Ambil riwayat berdasarkan tanggal
  Future<List<PrayerHistory>> getPrayerHistoryByDate(String date) async {
    final db = await instance.database;
    final result = await db.query(
      'prayer_history',
      where: 'date = ?',
      whereArgs: [date],
      orderBy: 'id ASC',
    );
    return result.map((json) => PrayerHistory.fromMap(json)).toList();
  }

  // Ambil statistik mingguan
  Future<Map<String, int>> getWeeklyStats(String startDate, String endDate) async {
    final db = await instance.database;
    final result = await db.query(
      'prayer_history',
      where: 'date BETWEEN ? AND ? AND isCompleted = 1',
      whereArgs: [startDate, endDate],
    );
    
    Map<String, int> stats = {
      'Subuh': 0,
      'Dzuhur': 0,
      'Ashar': 0,
      'Maghrib': 0,
      'Isya': 0,
    };

    for (var row in result) {
      String prayerType = row['prayerType'] as String;
      if (stats.containsKey(prayerType)) {
        stats[prayerType] = stats[prayerType]! + 1;
      }
    }

    return stats;
  }

  // Update status shalat selesai
  Future<int> markPrayerCompleted(int id, String completedTime) async {
    final db = await instance.database;
    return await db.update(
      'prayer_history',
      {'isCompleted': 1, 'completedTime': completedTime},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deletePrayerHistory(int id) async {
    final db = await instance.database;
    return await db.delete('prayer_history', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> updatePrayerHistory(PrayerHistory history) async {
    final db = await instance.database;
    return await db.update(
      'prayer_history',
      history.toMap(),
      where: 'id = ?',
      whereArgs: [history.id],
    );
  }

  // Hapus semua data (untuk testing)
  Future<void> clearAllHistory() async {
    final db = await instance.database;
    await db.delete('prayer_history');
  }
}