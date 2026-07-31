import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/game_info.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('gogo_note.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE games (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        gameDateTime TEXT,
        shop TEXT,
        machine TEXT,
        machineNumber INTEGER,
        startTotalGame INTEGER,
        startBig INTEGER,
        startReg INTEGER,
        startCurrentGame INTEGER,
        currentTotalGame INTEGER,
        currentBig INTEGER,
        currentReg INTEGER,
        grapeCount INTEGER,
        sectionGrapeCount INTEGER,
        pekaHistory TEXT,
        investment INTEGER,
        payout INTEGER,
        memo TEXT
      )
    ''');
  }

  Future<int> insertGame(GameInfo game) async {
    final db = await instance.database;
    return await db.insert('games', game.toMap());
  }

  Future<int> updateGame(GameInfo game) async {
    final db = await instance.database;
    return await db.update(
      'games',
      game.toMap(),
      where: 'id = ?',
      whereArgs: [game.id],
    );
  }

  Future<List<GameInfo>> getAllGames() async {
    final db = await instance.database;
    final result = await db.query('games', orderBy: 'gameDateTime DESC');
    return result.map((json) => GameInfo.fromMap(json)).toList();
  }

  Future<int> deleteGame(int id) async {
    final db = await instance.database;
    return await db.delete(
      'games',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future close() async {
    final db = await instance.database;
    db.close();
  }
}
