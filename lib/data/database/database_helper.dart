import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  factory DatabaseHelper() => _instance;

  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'ticket_keeper.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id TEXT PRIMARY KEY,
        phone_number TEXT NOT NULL,
        member_level TEXT DEFAULT 'free',
        storage_used INTEGER DEFAULT 0,
        storage_total INTEGER DEFAULT 1073741824,
        ocr_mode TEXT DEFAULT 'local_first',
        cloud_backup_enabled INTEGER DEFAULT 0,
        theme TEXT DEFAULT 'system',
        created_at INTEGER NOT NULL,
        trial_expires_at INTEGER
      )
    ''');

    await db.execute('''
      CREATE TABLE tickets (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        ocr_text TEXT,
        collection_id TEXT,
        location TEXT,
        latitude REAL,
        longitude REAL,
        remark TEXT,
        create_time INTEGER NOT NULL,
        expire_date INTEGER,
        is_private INTEGER DEFAULT 0,
        last_modify_time INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE INDEX idx_ticket_create_time ON tickets(create_time DESC)
    ''');

    await db.execute('''
      CREATE INDEX idx_ticket_collection ON tickets(collection_id)
    ''');

    await db.execute('''
      CREATE TABLE images (
        id TEXT PRIMARY KEY,
        ticket_id TEXT NOT NULL,
        local_path TEXT NOT NULL,
        thumbnail_path TEXT NOT NULL,
        remote_url TEXT,
        sort_order INTEGER DEFAULT 0,
        is_backed_up INTEGER DEFAULT 0,
        FOREIGN KEY (ticket_id) REFERENCES tickets(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE INDEX idx_image_ticket ON images(ticket_id)
    ''');

    await db.execute('''
      CREATE TABLE tags (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL UNIQUE,
        usage_count INTEGER DEFAULT 0,
        user_id TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE ticket_tags (
        ticket_id TEXT NOT NULL,
        tag_id TEXT NOT NULL,
        PRIMARY KEY (ticket_id, tag_id),
        FOREIGN KEY (ticket_id) REFERENCES tickets(id) ON DELETE CASCADE,
        FOREIGN KEY (tag_id) REFERENCES tags(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE INDEX idx_ticket_tag ON ticket_tags(tag_id)
    ''');

    await db.execute('''
      CREATE TABLE collections (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        user_id TEXT NOT NULL,
        cover_image_id TEXT,
        create_time INTEGER NOT NULL,
        ticket_count INTEGER DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE trash_items (
        id TEXT PRIMARY KEY,
        ticket_id TEXT NOT NULL,
        ticket_snapshot TEXT NOT NULL,
        delete_time INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE operation_logs (
        id TEXT PRIMARY KEY,
        ticket_id TEXT NOT NULL,
        operation_type TEXT NOT NULL,
        operate_time INTEGER NOT NULL,
        user_id TEXT,
        remark TEXT
      )
    ''');

    await db.execute('''
      CREATE INDEX idx_operation_log_ticket ON operation_logs(ticket_id)
    ''');

    await db.execute('''
      CREATE INDEX idx_operation_log_time ON operation_logs(operate_time DESC)
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
    _database = null;
  }

  Future<void> deleteDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'ticket_keeper.db');
    await databaseFactory.deleteDatabase(path);
    _database = null;
  }
}
