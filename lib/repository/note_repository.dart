import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:mobilelab6cet102/models/note.dart';

class NotesRepository {
  static const _dbName = 'notes_database.db';
  static const _tableName = 'notes';

  Future<Database> _database() async {
    return openDatabase(
      join(await getDatabasesPath(), _dbName),
      version: 1,
      onCreate: (db, version) {
        return db.execute(
          'CREATE TABLE $_tableName(id INTEGER PRIMARY KEY, title TEXT, description TEXT, createdAt TEXT)',
        );
      },
    );
  }

  static Future<void> insert({required Note note}) async {
    final repo = NotesRepository();
    final db = await repo._database();
    await db.insert(_tableName, note.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  }

  static Future<void> update({required Note note}) async {
    final repo = NotesRepository();
    final db = await repo._database();
    await db.update(_tableName, note.toMap(), where: 'id=?', whereArgs: [note.id]);
  }

  static Future<void> delete({required int id}) async {
    final repo = NotesRepository();
    final db = await repo._database();
    await db.delete(_tableName, where: 'id=?', whereArgs: [id]);
  }

  static Future<List<Note>> getNotes() async {
    final repo = NotesRepository();
    final db = await repo._database();
    final maps = await db.query(_tableName, orderBy: 'createdAt DESC');
    return List.generate(maps.length, (i) {
      return Note(
        id: maps[i]['id'] as int?,
        title: maps[i]['title'] as String,
        description: maps[i]['description'] as String,
        createdAt: DateTime.parse(maps[i]['createdAt'] as String),
      );
    });
  }
}
