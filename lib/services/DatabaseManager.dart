import 'dart:async';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/user.dart';
import '../models/note.dart';
import '../models/task.dart';

class DatabaseManager {
  DatabaseManager._privateConstructor();
  static final DatabaseManager instance = DatabaseManager._privateConstructor();

  static Database? _database;

  static const String _tableUsers = 'users';
  static const String _userId = 'id';
  static const String _userEmail = 'email';
  static const String _userPassword = 'password';

  static const String _tableNotes = 'notes';
  static const String _noteId = 'id';
  static const String _noteTitle = 'title';
  static const String _noteContent = 'content';
  static const String _noteCreatedAt = 'created_at';
  static const String _noteUpdatedAt = 'updated_at';
  static const String _noteUserId = 'user_id';

  static const String _noteFontSize = 'font_size';
  static const String _noteBold = 'bold';
  static const String _noteItalic = 'italic';
  static const String _noteFontFamily = 'font_family';
  static const String _noteTextColor = 'text_color';

  static const String _tableTasks = 'tasks';
  static const String _taskId = 'id';
  static const String _taskTitle = 'title';
  static const String _taskDone = 'done';
  static const String _taskCreatedAt = 'created_at';
  static const String _taskUserId = 'user_id';

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    final databasesPath = await getDatabasesPath();
    final path = join(databasesPath, 'notebook_app.db');
    return await openDatabase(
      path,
      version: 2,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  FutureOr<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $_tableUsers (
        $_userId INTEGER PRIMARY KEY AUTOINCREMENT,
        $_userEmail TEXT NOT NULL UNIQUE,
        $_userPassword TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE $_tableNotes (
        $_noteId INTEGER PRIMARY KEY AUTOINCREMENT,
        $_noteTitle TEXT,
        $_noteContent TEXT,
        $_noteCreatedAt TEXT NOT NULL,
        $_noteUpdatedAt TEXT,
        $_noteUserId INTEGER NOT NULL,
        $_noteFontSize REAL DEFAULT 16.0,
        $_noteBold INTEGER DEFAULT 0,
        $_noteItalic INTEGER DEFAULT 0,
        $_noteFontFamily TEXT DEFAULT 'Roboto',
        $_noteTextColor TEXT DEFAULT '#000000',
        FOREIGN KEY ($_noteUserId) REFERENCES $_tableUsers ($_userId) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE $_tableTasks (
        $_taskId INTEGER PRIMARY KEY AUTOINCREMENT,
        $_taskTitle TEXT NOT NULL,
        $_taskDone INTEGER NOT NULL DEFAULT 0,
        $_taskCreatedAt TEXT NOT NULL,
        $_taskUserId INTEGER NOT NULL,
        FOREIGN KEY ($_taskUserId) REFERENCES $_tableUsers ($_userId) ON DELETE CASCADE
      )
    ''');
  }

  FutureOr<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2 && newVersion >= 2) {
      try {
        await db.execute("ALTER TABLE $_tableNotes ADD COLUMN $_noteFontSize REAL DEFAULT 16.0;");
      } catch (_) {}
      try {
        await db.execute("ALTER TABLE $_tableNotes ADD COLUMN $_noteBold INTEGER DEFAULT 0;");
      } catch (_) {}
      try {
        await db.execute("ALTER TABLE $_tableNotes ADD COLUMN $_noteItalic INTEGER DEFAULT 0;");
      } catch (_) {}
      try {
        await db.execute("ALTER TABLE $_tableNotes ADD COLUMN $_noteFontFamily TEXT DEFAULT 'Roboto';");
      } catch (_) {}
      try {
        await db.execute("ALTER TABLE $_tableNotes ADD COLUMN $_noteTextColor TEXT DEFAULT '#000000';");
      } catch (_) {}
    }
  }

  Future<int> createUser(User user) async {
    final db = await database;
    final id = await db.insert(
      _tableUsers,
      user.toMap(),
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
    user.id = id;
    return id;
  }

  Future<User?> getUserByEmail(String email) async {
    final db = await database;
    final res = await db.query(
      _tableUsers,
      where: '$_userEmail = ?',
      whereArgs: [email],
      limit: 1,
    );
    if (res.isEmpty) return null;
    return User.fromMap(res.first);
  }

  Future<User?> authenticate(String email, String password) async {
    final db = await database;
    final res = await db.query(
      _tableUsers,
      where: '$_userEmail = ? AND $_userPassword = ?',
      whereArgs: [email, password],
      limit: 1,
    );
    if (res.isEmpty) return null;
    return User.fromMap(res.first);
  }


  Future<int> insertNote(Note note) async {
    final db = await database;
    final id = await db.insert(_tableNotes, note.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
    note.id = id;
    return id;
  }

  Future<int> updateNote(Note note) async {
    if (note.id == null) throw ArgumentError('Note.id est null');
    final db = await database;
    return await db.update(
      _tableNotes,
      note.toMap(),
      where: '$_noteId = ?',
      whereArgs: [note.id],
    );
  }

  Future<int> deleteNote(int id) async {
    final db = await database;
    return await db.delete(_tableNotes, where: '$_noteId = ?', whereArgs: [id]);
  }

  Future<List<Note>> getAllNotes(int userId) async {
    final db = await database;
    final res = await db.query(
      _tableNotes,
      where: '$_noteUserId = ?',
      whereArgs: [userId],
      orderBy: '$_noteCreatedAt DESC',
    );
    return res.map((m) => Note.fromMap(m)).toList();
  }

  Future<Note?> getNoteById(int id) async {
    final db = await database;
    final res = await db.query(_tableNotes, where: '$_noteId = ?', whereArgs: [id], limit: 1);
    if (res.isEmpty) return null;
    return Note.fromMap(res.first);
  }


  Future<int> insertTask(Task task) async {
    final db = await database;
    final id = await db.insert(_tableTasks, task.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
    task.id = id;
    return id;
  }

  Future<int> updateTask(Task task) async {
    if (task.id == null) throw ArgumentError('Task.id est null');
    final db = await database;
    return await db.update(_tableTasks, task.toMap(), where: '$_taskId = ?', whereArgs: [task.id]);
  }

  Future<int> deleteTask(int id) async {
    final db = await database;
    return await db.delete(_tableTasks, where: '$_taskId = ?', whereArgs: [id]);
  }

  Future<List<Task>> getAllTasks(int userId) async {
    final db = await database;
    final res = await db.query(_tableTasks, where: '$_taskUserId = ?', whereArgs: [userId], orderBy: '$_taskCreatedAt DESC');
    return res.map((m) => Task.fromMap(m)).toList();
  }


  Future<void> deleteDatabaseFile() async {
    final databasesPath = await getDatabasesPath();
    final path = join(databasesPath, 'notebook_app.db');
    await deleteDatabase(path);
    _database = null;
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
    _database = null;
  }
}
