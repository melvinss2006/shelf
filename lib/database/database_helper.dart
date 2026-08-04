import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  DatabaseHelper._();

  static final DatabaseHelper instance = DatabaseHelper._();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) {
      return _database!;
    }

    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'shelf.db');

    return await openDatabase(
      path,
      version: 3,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(
    Database db,
    int version,
  ) async {
    await db.execute('''
      CREATE TABLE products(
        id TEXT PRIMARY KEY,
        barcode TEXT UNIQUE NOT NULL,
        name TEXT,
        sectionId TEXT,
        description TEXT,
        images TEXT,
        coverImage TEXT,
        createdAt TEXT,
        updatedAt TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE sections(
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        description TEXT,
        createdAt TEXT,
        updatedAt TEXT
      )
    ''');

    await db.execute(
      'CREATE INDEX idx_products_barcode ON products(barcode)',
    );
  }

  Future<void> _onUpgrade(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    if (oldVersion < 2) {
      try {
        await db.execute(
          'ALTER TABLE products ADD COLUMN updatedAt TEXT',
        );
      } catch (_) {}

      try {
        await db.execute(
          'CREATE UNIQUE INDEX idx_products_unique_barcode ON products(barcode)',
        );
      } catch (_) {}
    }

    if (oldVersion < 3) {
      try {
        await db.execute(
          'ALTER TABLE sections ADD COLUMN updatedAt TEXT',
        );
      } catch (_) {}
    }
  }

  Future<void> closeDatabase() async {
    if (_database != null) {
      await _database!.close();
      _database = null;
    }
  }

  Future<void> deleteDatabaseFile() async {
    await closeDatabase();

    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'shelf.db');

    await deleteDatabase(path);
  }
}