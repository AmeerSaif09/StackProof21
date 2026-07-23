import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/project.dart';

/// All data lives in a local SQLite database on the device
/// (no network calls, nothing leaves the phone).
class DatabaseHelper {
  DatabaseHelper._internal();
  static final DatabaseHelper instance = DatabaseHelper._internal();

  static Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'stackproof.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE projects (
            id TEXT PRIMARY KEY,
            title TEXT NOT NULL,
            role TEXT,
            description TEXT,
            techStack TEXT,
            status TEXT NOT NULL,
            startDate TEXT NOT NULL,
            endDate TEXT,
            link TEXT,
            achievements TEXT,
            createdAt TEXT NOT NULL,
            updatedAt TEXT NOT NULL
          )
        ''');
        await db.execute(
          'CREATE INDEX idx_projects_title ON projects(title)',
        );
        await db.execute(
          'CREATE INDEX idx_projects_status ON projects(status)',
        );
      },
    );
  }

  Future<void> insertProject(Project project) async {
    final db = await database;
    await db.insert(
      'projects',
      project.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> updateProject(Project project) async {
    final db = await database;
    await db.update(
      'projects',
      project.toMap(),
      where: 'id = ?',
      whereArgs: [project.id],
    );
  }

  Future<void> deleteProject(String id) async {
    final db = await database;
    await db.delete('projects', where: 'id = ?', whereArgs: [id]);
  }

  /// Fetch projects, optionally filtered by a search query (title / tech
  /// stack / role) and/or a status filter.
  Future<List<Project>> getProjects({
    String? query,
    ProjectStatus? status,
  }) async {
    final db = await database;

    final whereClauses = <String>[];
    final whereArgs = <Object?>[];

    if (query != null && query.trim().isNotEmpty) {
      whereClauses.add(
        '(title LIKE ? OR techStack LIKE ? OR role LIKE ? OR description LIKE ?)',
      );
      final like = '%${query.trim()}%';
      whereArgs.addAll([like, like, like, like]);
    }

    if (status != null) {
      whereClauses.add('status = ?');
      whereArgs.add(status.name);
    }

    final result = await db.query(
      'projects',
      where: whereClauses.isEmpty ? null : whereClauses.join(' AND '),
      whereArgs: whereArgs.isEmpty ? null : whereArgs,
      orderBy: 'updatedAt DESC',
    );

    return result.map((e) => Project.fromMap(e)).toList();
  }

  Future<int> countAll() async {
    final db = await database;
    final result = await db.rawQuery('SELECT COUNT(*) as c FROM projects');
    return Sqflite.firstIntValue(result) ?? 0;
  }
}
