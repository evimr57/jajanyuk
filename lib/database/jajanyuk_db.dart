import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class JajanyukDb {
  static final JajanyukDb instance = JajanyukDb._init();
  static Database? _database;

  JajanyukDb._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('db_jajanyuk.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    // Tabel user
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL,
        foto TEXT
      )
    ''');

    // Tabel bookmark
    await db.execute('''
      CREATE TABLE bookmarks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        place_id TEXT NOT NULL,
        nama_tempat TEXT NOT NULL,
        alamat TEXT,
        foto_url TEXT,
        rating REAL,
        FOREIGN KEY (user_id) REFERENCES users (id)
      )
    ''');
  }

  Future closeDB() async {
    final db = await instance.database;
    db.close();
  }
}
