import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/search_history.dart';

/// Akses tunggal (singleton) ke database SQLite riwayat pencarian.
class HistoryRepository {
  HistoryRepository._();
  static final HistoryRepository instance = HistoryRepository._();

  static const String _dbName = 'aqi_history.db';
  static const String _table = 'search_history';

  Database? _db;

  Future<Database> get _database async => _db ??= await _open();

  Future<Database> _open() async {
    final path = p.join(await getDatabasesPath(), _dbName);
    return openDatabase(
      path,
      version: 2,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $_table (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            keyword TEXT NOT NULL,
            city TEXT NOT NULL,
            aqi INTEGER NOT NULL,
            category TEXT NOT NULL,
            searched_at TEXT NOT NULL
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        // Versi 1 belum punya kolom keyword; tambahkan tanpa menghapus data lama.
        if (oldVersion < 2) {
          await db.execute(
            "ALTER TABLE $_table ADD COLUMN keyword TEXT NOT NULL DEFAULT ''",
          );
        }
      },
    );
  }

  /// Menyimpan pencarian. Entri dengan kata kunci sama diganti agar riwayat tetap unik.
  Future<void> add(SearchHistory item) async {
    final db = await _database;
    await db.transaction((txn) async {
      await txn.delete(
        _table,
        where: 'LOWER(keyword) = ?',
        whereArgs: [item.keyword.toLowerCase()],
      );
      await txn.insert(_table, item.toMap());
    });
  }

  Future<List<SearchHistory>> findAll() async {
    final db = await _database;
    final rows = await db.query(_table, orderBy: 'searched_at DESC');
    return rows.map(SearchHistory.fromMap).toList();
  }

  Future<void> delete(int id) async {
    final db = await _database;
    await db.delete(_table, where: 'id = ?', whereArgs: [id]);
  }

  Future<void> clear() async {
    final db = await _database;
    await db.delete(_table);
  }
}