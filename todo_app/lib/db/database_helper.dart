import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  static const _dbName = 'todo_app.db';
  static const _dbVersion = 2;

  Database? _db;

  Future<Database> get database async {
    _db ??= await _open();
    return _db!;
  }

  Future<Database> _open() async {
    final dir = await getDatabasesPath();
    final path = join(dir, _dbName);
    return openDatabase(
      path,
      version: _dbVersion,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await _createV1(db);
        await _migrateToV2(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        debugPrint('Migrasi database v$oldVersion -> v$newVersion');
        if (oldVersion < 2) {
          await _migrateToV2(db);
        }
      },
    );
  }

  Future<void> _createV1(Database db) async {
    await db.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE,
        color_hex TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE tasks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        category_id INTEGER NOT NULL,
        title TEXT NOT NULL,
        description TEXT NOT NULL DEFAULT '',
        priority INTEGER NOT NULL DEFAULT 1,
        due_date TEXT,
        is_completed INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE CASCADE
      )
    ''');

    await db.insert('categories', {'name': 'Kuliah', 'color_hex': '#3F51B5'});
    await db.insert('categories', {'name': 'Pribadi', 'color_hex': '#FF9800'});
    await db.insert('categories', {'name': 'Kerja', 'color_hex': '#009688'});
  }

  Future<void> _migrateToV2(Database db) async {
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_tasks_category ON tasks(category_id)',
    );
    await db.execute(
      'CREATE INDEX IF NOT EXISTS idx_tasks_due ON tasks(due_date)',
    );
  }
}