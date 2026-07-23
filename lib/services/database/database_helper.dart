import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:phia_farmer_survey/utils/logger.dart';
import 'dart:async';

/// SQLite database lifecycle manager.
///
/// Handles database creation, migration, and connection management
/// using the singleton pattern to ensure a single database instance.
class DatabaseHelper {
  // ---------------------------------------------------------------------------
  // Singleton
  // ---------------------------------------------------------------------------
  DatabaseHelper._();
  static DatabaseHelper? _instance;
  static DatabaseHelper get instance {
    _instance ??= DatabaseHelper._();
    return _instance!;
  }

  // ---------------------------------------------------------------------------
  // Constants
  // ---------------------------------------------------------------------------
  static const String _tag = 'DatabaseHelper';
  static const String _dbName = 'phia_survey.db';
  static const int _dbVersion = 1;

  // ---------------------------------------------------------------------------
  // Database reference
  // ---------------------------------------------------------------------------
  Database? _database;
  Completer<Database>? _dbOpenCompleter;

  /// Returns the database instance, initializing it lazily if needed.
  Future<Database> get database async {
    if (_database != null && _database!.isOpen) {
      return _database!;
    }
    // If initialization is already in progress, wait for it to complete.
    if (_dbOpenCompleter != null) {
      return _dbOpenCompleter!.future;
    }

    // First caller triggers initialization.
    _dbOpenCompleter = Completer<Database>();
    try {
      final db = await _initDatabase();
      _database = db;
      _dbOpenCompleter!.complete(db);
      return db;
    } catch (e) {
      _dbOpenCompleter!.completeError(e);
      rethrow;
    } finally {
      // Allow re-initialization on next call if this one failed.
      _dbOpenCompleter = null;
    }
  }

  // ---------------------------------------------------------------------------
  // Initialization
  // ---------------------------------------------------------------------------

  Future<Database> _initDatabase() async {
    try {
      final dbPath = await getDatabasesPath();
      final path = join(dbPath, _dbName);

      AppLogger.info(_tag, 'Initializing database at: $path');

      return await openDatabase(
        path,
        version: _dbVersion,
        onCreate: _onCreate,
        onUpgrade: _onUpgrade,
      );
    } catch (e, stack) {
      AppLogger.error(_tag, 'Failed to initialize database: $e\n$stack',
      );
      rethrow;
    }
  }

  // ---------------------------------------------------------------------------
  // Schema creation
  // ---------------------------------------------------------------------------

  Future<void> _onCreate(Database db, int version) async {
    AppLogger.info(_tag, 'Creating database schema (version $version)',
    );

    final batch = db.batch();

    // ── surveys table ──────────────────────────────────────────────────────
    batch.execute('''
      CREATE TABLE surveys (
        surveyId TEXT PRIMARY KEY,
        farmerName TEXT NOT NULL,
        fatherName TEXT,
        gender TEXT NOT NULL,
        mobileNumber TEXT NOT NULL,
        aadhaarNumber TEXT,
        village TEXT NOT NULL,
        panchayat TEXT NOT NULL,
        block TEXT NOT NULL,
        district TEXT NOT NULL DEFAULT 'Pathankot',
        state TEXT NOT NULL DEFAULT 'Punjab',
        landArea REAL NOT NULL,
        landUnit TEXT NOT NULL,
        primaryCrop TEXT NOT NULL,
        latitude REAL,
        longitude REAL,
        photoLocalPath TEXT,
        photoUrl TEXT,
        photoStoragePath TEXT,
        remarks TEXT,
        status TEXT NOT NULL DEFAULT 'draft',
        syncStatus TEXT NOT NULL DEFAULT 'local',
        isDeleted INTEGER NOT NULL DEFAULT 0,
        deletedAt TEXT,
        deletedBy TEXT,
        syncAttempts INTEGER NOT NULL DEFAULT 0,
        lastSyncError TEXT,
        createdBy TEXT NOT NULL,
        createdByName TEXT NOT NULL,
        createdByEmail TEXT NOT NULL,
        createdByRole TEXT NOT NULL DEFAULT 'staff',
        updatedBy TEXT,
        updatedByName TEXT,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL,
        submittedAt TEXT,
        lastSyncedAt TEXT
      )
    ''');

    // ── surveys indexes ────────────────────────────────────────────────────
    batch.execute(
      'CREATE INDEX idx_surveys_createdBy ON surveys(createdBy)',
    );
    batch.execute(
      'CREATE INDEX idx_surveys_status ON surveys(status)',
    );
    batch.execute(
      'CREATE INDEX idx_surveys_syncStatus ON surveys(syncStatus)',
    );
    batch.execute(
      'CREATE INDEX idx_surveys_village ON surveys(village)',
    );
    batch.execute(
      'CREATE INDEX idx_surveys_mobileNumber ON surveys(mobileNumber)',
    );
    batch.execute(
      'CREATE INDEX idx_surveys_createdAt ON surveys(createdAt)',
    );
    batch.execute(
      'CREATE INDEX idx_surveys_farmerName ON surveys(farmerName)',
    );

    // ── user_profile table ─────────────────────────────────────────────────
    batch.execute('''
      CREATE TABLE user_profile (
        uid TEXT PRIMARY KEY,
        email TEXT NOT NULL,
        displayName TEXT NOT NULL,
        phoneNumber TEXT,
        role TEXT NOT NULL,
        isActive INTEGER NOT NULL DEFAULT 1,
        lastLoginAt TEXT,
        lastSyncAt TEXT,
        pendingSyncCount INTEGER NOT NULL DEFAULT 0,
        totalSurveys INTEGER NOT NULL DEFAULT 0,
        createdAt TEXT,
        updatedAt TEXT,
        createdBy TEXT,
        cachedAt TEXT NOT NULL
      )
    ''');

    // ── sync_metadata table ────────────────────────────────────────────────
    batch.execute('''
      CREATE TABLE sync_metadata (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');

    // ── farmer_index table ─────────────────────────────────────────────────
    batch.execute('''
      CREATE TABLE farmer_index (
        surveyId TEXT PRIMARY KEY,
        farmerName TEXT NOT NULL,
        mobileNumber TEXT NOT NULL,
        aadhaarNumber TEXT,
        village TEXT NOT NULL,
        createdBy TEXT NOT NULL
      )
    ''');

    batch.execute(
      'CREATE INDEX idx_farmer_mobile ON farmer_index(mobileNumber)',
    );
    batch.execute(
      'CREATE INDEX idx_farmer_aadhaar ON farmer_index(aadhaarNumber)',
    );
    batch.execute(
      'CREATE INDEX idx_farmer_name_village ON farmer_index(farmerName, village)',
    );

    // ── db_version table ───────────────────────────────────────────────────
    batch.execute('''
      CREATE TABLE db_version (version INTEGER PRIMARY KEY)
    ''');
    batch.execute('INSERT INTO db_version VALUES (1)');

    await batch.commit(noResult: true);

    AppLogger.info(_tag, 'Database schema created successfully',
    );
  }

  // ---------------------------------------------------------------------------
  // Migration
  // ---------------------------------------------------------------------------

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    AppLogger.info(_tag, 'Upgrading database from version $oldVersion to $newVersion',
    );

    // Placeholder for future migrations.
    // Example:
    // if (oldVersion < 2) {
    //   await db.execute('ALTER TABLE surveys ADD COLUMN newField TEXT');
    // }
  }

  // ---------------------------------------------------------------------------
  // Lifecycle
  // ---------------------------------------------------------------------------

  /// Closes the database connection and releases resources.
  Future<void> close() async {
    try {
      if (_database != null && _database!.isOpen) {
        await _database!.close();
        AppLogger.info(_tag, 'Database closed');
      }
    } catch (e) {
      AppLogger.error(_tag, 'Error closing database: $e');
    } finally {
      _database = null;
    }
  }
}
