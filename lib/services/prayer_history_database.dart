import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'dart:async';

class PrayerHistory {
  final int id;
  final String date;
  final String prayerType;

  PrayerHistory({
    required this.id,
    required this.date,
    required this.prayerType,
  });

  // Mengonversi objek menjadi Map (untuk menyimpan di SQLite)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': date,
      'prayerType': prayerType,
    };
  }

  // Mengonversi Map (hasil query dari SQLite) menjadi objek PrayerHistory
  factory PrayerHistory.fromMap(Map<String, dynamic> map) {
    return PrayerHistory(
      id: map['id'],
      date: map['date'],
      prayerType: map['prayerType'],
    );
  }
}

class PrayerHistoryDatabase {
  static final PrayerHistoryDatabase instance = PrayerHistoryDatabase._init();
  static Database? _database;

  PrayerHistoryDatabase._init();

  // Mendapatkan database atau membuka jika belum ada
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('prayer_history.db');
    return _database!;
  }

  // Membuka database SQLite
  Future<Database> _initDB(String path) async {
    final dbPath = await getDatabasesPath();
    final pathWithDb = join(dbPath, path);
    return await openDatabase(pathWithDb, version: 1, onCreate: _onCreate);
  }

  // Membuat tabel baru jika database belum ada
  Future _onCreate(Database db, int version) async {
    await db.execute('''
    CREATE TABLE prayer_history(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      date TEXT,
      prayerType TEXT
    )
    ''');
  }

  // Menambahkan riwayat shalat ke database
  Future<int> addPrayerHistory(PrayerHistory history) async {
    final db = await instance.database;
    return await db.insert('prayer_history', history.toMap());
  }

  // Mengambil semua riwayat shalat dari database
  Future<List<PrayerHistory>> getPrayerHistory() async {
    final db = await instance.database;
    final result = await db.query('prayer_history');
    return result.map((json) => PrayerHistory.fromMap(json)).toList();
  }

  // Menghapus riwayat shalat berdasarkan ID
  Future<int> deletePrayerHistory(int id) async {
    final db = await instance.database;
    return await db.delete('prayer_history', where: 'id = ?', whereArgs: [id]);
  }

  // Memperbarui riwayat shalat berdasarkan ID
  Future<int> updatePrayerHistory(PrayerHistory history) async {
    final db = await instance.database;
    return await db.update(
      'prayer_history',
      history.toMap(),
      where: 'id = ?',
      whereArgs: [history.id],
    );
  }
}
