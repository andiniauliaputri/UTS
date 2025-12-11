import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:flutter/foundation.dart'; // untuk debugPrint
import '../models/prayer_record_model.dart';

class PrayerRecordService {
  static final PrayerRecordService instance = PrayerRecordService._init();
  static Database? _database;
  static bool _isInitializing = false;

  PrayerRecordService._init();

  Future<Database> get database async {
    // ❌ HAPUS BARIS INI (sudah di main.dart)
    // WidgetsFlutterBinding.ensureInitialized();
    
    if (_database != null) return _database!;
    
    // Prevent multiple simultaneous initializations
    if (_isInitializing) {
      // Wait for initialization to complete
      while (_isInitializing) {
        await Future.delayed(const Duration(milliseconds: 100));
      }
      if (_database != null) return _database!;
    }
    
    _isInitializing = true;
    try {
      _database = await _initDB('prayer_records.db');
      return _database!;
    } finally {
      _isInitializing = false;
    }
  }

  Future<Database> _initDB(String filePath) async {
    try {
      final dbPath = await getDatabasesPath();
      final path = join(dbPath, filePath);

      debugPrint('Initializing database at: $path'); // ✅ Ganti print dengan debugPrint

      final database = await openDatabase(
        path,
        version: 1,
        onCreate: _createDB,
        onOpen: (db) {
          debugPrint('Database opened successfully');
        },
      );
      
      return database;
    } catch (e) {
      debugPrint('Error initializing database: $e');
      debugPrint('Stack trace: ${StackTrace.current}');
      rethrow;
    }
  }

  Future<void> _createDB(Database db, int version) async {
    try {
      await db.execute('''
        CREATE TABLE prayer_records (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          date TEXT NOT NULL,
          prayer TEXT NOT NULL,
          note TEXT
        )
      ''');
      debugPrint('Database table created successfully');
    } catch (e) {
      debugPrint('Error creating database table: $e');
      rethrow;
    }
  }

  Future<int> insertPrayerRecord(PrayerRecord prayerRecord) async {
    try {
      final db = await database;
      final result = await db.insert(
        'prayer_records',
        prayerRecord.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      debugPrint('Prayer record inserted with id: $result');
      return result;
    } catch (e) {
      debugPrint('Error inserting prayer record: $e');
      rethrow;
    }
  }

  Future<List<PrayerRecord>> getAllPrayerRecords() async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        'prayer_records',
        orderBy: 'date DESC, id DESC',
      );
      
      final records = List.generate(maps.length, (i) {
        return PrayerRecord.fromMap(maps[i]);
      });
      
      debugPrint('Retrieved ${records.length} prayer records');
      return records;
    } catch (e) {
      debugPrint('Error getting prayer records: $e');
      return [];
    }
  }

  Future<List<PrayerRecord>> getPrayerRecordsByDate(String date) async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        'prayer_records',
        where: 'date = ?',
        whereArgs: [date],
        orderBy: 'id DESC',
      );
      
      final records = List.generate(maps.length, (i) {
        return PrayerRecord.fromMap(maps[i]);
      });
      
      debugPrint('Retrieved ${records.length} prayer records for date: $date');
      return records;
    } catch (e) {
      debugPrint('Error getting prayer records by date: $e');
      return [];
    }
  }

  Future<List<PrayerRecord>> getPrayerRecordsByDateRange(String startDate, String endDate) async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        'prayer_records',
        where: 'date BETWEEN ? AND ?',
        whereArgs: [startDate, endDate],
        orderBy: 'date DESC, id DESC',
      );
      
      final records = List.generate(maps.length, (i) {
        return PrayerRecord.fromMap(maps[i]);
      });
      
      debugPrint('Retrieved ${records.length} prayer records between $startDate and $endDate');
      return records;
    } catch (e) {
      debugPrint('Error getting prayer records by date range: $e');
      return [];
    }
  }

  Future<int> updatePrayerRecord(PrayerRecord prayerRecord) async {
    try {
      final db = await database;
      final result = await db.update(
        'prayer_records',
        prayerRecord.toMap(),
        where: 'id = ?',
        whereArgs: [prayerRecord.id],
      );
      debugPrint('Prayer record updated: $result rows affected');
      return result;
    } catch (e) {
      debugPrint('Error updating prayer record: $e');
      return 0;
    }
  }

  Future<int> deletePrayerRecord(int id) async {
    try {
      final db = await database;
      final result = await db.delete(
        'prayer_records',
        where: 'id = ?',
        whereArgs: [id],
      );
      debugPrint('Prayer record deleted: $result rows affected');
      return result;
    } catch (e) {
      debugPrint('Error deleting prayer record: $e');
      return 0;
    }
  }

  Future<int> deleteAllPrayerRecords() async {
    try {
      final db = await database;
      final result = await db.delete('prayer_records');
      debugPrint('All prayer records deleted: $result rows affected');
      return result;
    } catch (e) {
      debugPrint('Error deleting all prayer records: $e');
      return 0;
    }
  }

  // Method untuk mendapatkan statistik
  Future<Map<String, int>> getPrayerStats() async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> result = await db.rawQuery('''
        SELECT prayer, COUNT(*) as count
        FROM prayer_records
        GROUP BY prayer
      ''');
      
      Map<String, int> stats = {};
      for (var row in result) {
        stats[row['prayer'] as String] = row['count'] as int;
      }
      
      debugPrint('Prayer stats: $stats');
      return stats;
    } catch (e) {
      debugPrint('Error getting prayer stats: $e');
      return {};
    }
  }

  // Method untuk mendapatkan total record
  Future<int> getTotalRecords() async {
    try {
      final db = await database;
      final result = await db.rawQuery('SELECT COUNT(*) as count FROM prayer_records');
      final count = Sqflite.firstIntValue(result) ?? 0;
      debugPrint('Total prayer records: $count');
      return count;
    } catch (e) {
      debugPrint('Error getting total records: $e');
      return 0;
    }
  }

  // Method untuk menutup database
  Future<void> close() async {
    try {
      if (_database != null) {
        await _database!.close();
        _database = null;
        debugPrint('Database closed successfully');
      }
    } catch (e) {
      debugPrint('Error closing database: $e');
    }
  }

  // Method untuk reset database (untuk testing)
  Future<void> resetDatabase() async {
    try {
      final dbPath = await getDatabasesPath();
      final path = join(dbPath, 'prayer_records.db');
      
      // Close existing connection
      await close();
      
      // Delete database file
      await deleteDatabase(path);
      _database = null;
      
      debugPrint('Database reset successfully');
      
      // Reinitialize
      await database;
    } catch (e) {
      debugPrint('Error resetting database: $e');
      rethrow;
    }
  }
}