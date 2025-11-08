import 'dart:io';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'grade.dart';

class DatabaseHelper {
  static Database? _database;
  static final DatabaseHelper instance = DatabaseHelper._privateConstructor();
  DatabaseHelper._privateConstructor();

  Future<Database> get database async {
    if (_database != null) return _database!;

    Directory dir = await getApplicationDocumentsDirectory();
    String path = join(dir.path, 'gradebook.db');

    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      sqfliteFfiInit();
      _database = await databaseFactoryFfi.openDatabase(
        path,
        options: OpenDatabaseOptions(
          version: 1,
          onCreate: _onCreate,
        ),
      );
      // ignore: avoid_print
      print("✅ Using FFI-based SQLite factory for desktop.");
    } else {
      _database = await openDatabase(
        path,
        version: 1,
        onCreate: _onCreate,
      );
      // ignore: avoid_print
      print("✅ Using default SQLite factory for mobile.");
    }

    return _database!;
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE grades (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        studentName TEXT,
        subject TEXT,
        marks REAL,
        grade TEXT
      )
    ''');
  }

  Future<int> insertGrade(Grade grade) async {
    final db = await instance.database;
    return await db.insert('grades', grade.toMap());
  }

  Future<List<Grade>> getAllGrades() async {
    final db = await instance.database;
    final result = await db.query('grades', orderBy: 'studentName ASC');
    return result.map((e) => Grade.fromMap(e)).toList();
  }

  Future<int> updateGrade(Grade grade) async {
    final db = await instance.database;
    return await db.update(
      'grades',
      grade.toMap(),
      where: 'id = ?',
      whereArgs: [grade.id],
    );
  }

  Future<int> deleteGrade(int id) async {
    final db = await instance.database;
    return await db.delete(
      'grades',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}