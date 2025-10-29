import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/prayer_record_model.dart';

class PrayerRecordService {
  static final PrayerRecordService instance = PrayerRecordService._init();
  static Database? _database;

  PrayerRecordService._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('prayer_records.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE prayer_records (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date TEXT,
        prayer TEXT,
        note TEXT
      )
    ''');
  }

  Future<void> insertPrayerRecord(PrayerRecord prayerRecord) async {
    final db = await instance.database;
    await db.insert('prayer_records', prayerRecord.toMap());
  }

  Future<List<PrayerRecord>> getAllPrayerRecords() async {
    final db = await instance.database;
    final List<Map<String, dynamic>> maps = await db.query('prayer_records');
    return List.generate(maps.length, (i) {
      return PrayerRecord.fromMap(maps[i]);
    });
  }

  Future<void> updatePrayerRecord(PrayerRecord prayerRecord) async {
    final db = await instance.database;
    await db.update('prayer_records', prayerRecord.toMap(),
        where: 'id = ?', whereArgs: [prayerRecord.id]);
  }

  Future<void> deletePrayerRecord(int id) async {
    final db = await instance.database;
    await db.delete('prayer_records', where: 'id = ?', whereArgs: [id]);
  }
}
