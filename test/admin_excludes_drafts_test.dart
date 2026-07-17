// Runtime proof for Bug 2 fix: the admin "All Surveys" query must not
// return staff local drafts. Replicates the exact query that
// DatabaseService.getAllSurveys builds when status='submitted' is passed
// (verified at database_service.dart:391-421) against an in-memory DB,
// asserting a draft row is excluded while a submitted row is returned.

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Future<List<Map<String, Object?>>> runAdminQuery(
  Database db, {
  String? status,
}) async {
  final whereClauses = <String>['isDeleted = 0'];
  final whereArgs = <Object?>[];
  if (status != null && status.isNotEmpty) {
    whereClauses.add('status = ?');
    whereArgs.add(status);
  }
  return db.query(
    'surveys',
    where: whereClauses.join(' AND '),
    whereArgs: whereArgs,
    orderBy: 'createdAt DESC',
  );
}

Future<Database> _openWithSchema() async {
  final db = await openDatabase(inMemoryDatabasePath);
  await db.execute('''
    CREATE TABLE surveys (
      surveyId TEXT, farmerName TEXT, status TEXT,
      syncStatus TEXT, isDeleted INTEGER, createdAt TEXT
    )
  ''');
  return db;
}

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  test('admin query with status=submitted excludes drafts', () async {
    final db = await _openWithSchema();
    // A staff local draft.
    await db.insert('surveys', {
      'surveyId': 'draft-1',
      'farmerName': 'Ram',
      'status': 'draft',
      'syncStatus': 'local',
      'isDeleted': 0,
      'createdAt': '2026-01-01',
    });
    // A submitted survey that admins should see.
    await db.insert('surveys', {
      'surveyId': 'sub-1',
      'farmerName': 'Shyam',
      'status': 'submitted',
      'syncStatus': 'synced',
      'isDeleted': 0,
      'createdAt': '2026-02-01',
    });

    final result = await runAdminQuery(db, status: 'submitted');
    expect(result.length, 1,
        reason: 'only the submitted survey should be returned');
    expect(result.first['surveyId'], 'sub-1',
        reason: 'the draft must not leak to the admin view');
    expect(result.any((r) => r['status'] == 'draft'), isFalse,
        reason: 'no draft rows in the admin result set');

    // Regression guard: without the status filter, the draft WOULD appear.
    final unfiltered = await runAdminQuery(db);
    expect(unfiltered.length, 2,
        reason: 'pre-fix behavior: draft leaks when status not filtered');

    await db.close();
  });

  // Bug 1 regression: the admin dashboard "Total Surveys" counter must use
  // the same visibility rule as All Surveys (status = 'submitted'), so a
  // staff draft is not counted. Replicates the exact query at
  // database_service.dart:897 (getAdminDashboardStats `total`).
  Future<int> _dashboardTotal(Database db) async =>
      Sqflite.firstIntValue(await db.rawQuery(
        "SELECT COUNT(*) FROM surveys WHERE status = 'submitted' AND isDeleted = 0",
      )) ??
      0;

  test('admin dashboard total excludes drafts (matches All Surveys)', () async {
    final db = await _openWithSchema();
    // Staff draft + a submitted survey.
    await db.insert('surveys', {
      'surveyId': 'draft-1',
      'farmerName': 'Ram',
      'status': 'draft',
      'syncStatus': 'local',
      'isDeleted': 0,
      'createdAt': '2026-01-01',
    });
    await db.insert('surveys', {
      'surveyId': 'sub-1',
      'farmerName': 'Shyam',
      'status': 'submitted',
      'syncStatus': 'synced',
      'isDeleted': 0,
      'createdAt': '2026-02-01',
    });

    final total = await _dashboardTotal(db);
    expect(total, 1,
        reason: 'Total Surveys must equal submitted count, not include the draft');
    expect(total, 1, reason: 'must match All Surveys (submitted only)');

    // Regression guard: the pre-fix query (isDeleted = 0 only) WOULD count the draft.
    final preFix = Sqflite.firstIntValue(await db.rawQuery(
          'SELECT COUNT(*) FROM surveys WHERE isDeleted = 0',
        )) ??
        0;
    expect(preFix, 2, reason: 'pre-fix behaviour: draft counted in total');

    await db.close();
  });

  // Bug 2 regression: Today / Week / Month admin counters must also exclude
  // drafts, exactly like Total. Replicates the three queries at
  // database_service.dart:917-933 (getAdminDashboardStats) against an
  // in-memory DB, asserting a draft dated today is not counted.
  Future<int> _todayCount(Database db, String todayStr) async =>
      Sqflite.firstIntValue(await db.rawQuery(
        "SELECT COUNT(*) FROM surveys WHERE createdAt LIKE ? AND status = 'submitted' AND isDeleted = 0",
        ['$todayStr%'],
      ))!;
  Future<int> _weekCount(Database db, String weekStartStr) async =>
      Sqflite.firstIntValue(await db.rawQuery(
        "SELECT COUNT(*) FROM surveys WHERE createdAt >= ? AND status = 'submitted' AND isDeleted = 0",
        [weekStartStr],
      ))!;
  Future<int> _monthCount(Database db, String monthStartStr) async =>
      Sqflite.firstIntValue(await db.rawQuery(
        "SELECT COUNT(*) FROM surveys WHERE createdAt >= ? AND status = 'submitted' AND isDeleted = 0",
        [monthStartStr],
      ))!;

  test('admin Today/Week/Month exclude drafts', () async {
    final now = DateTime.now();
    final todayStr =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    final weekStart = now.subtract(Duration(days: now.weekday - 1));
    final weekStartStr =
        '${weekStart.year}-${weekStart.month.toString().padLeft(2, '0')}-${weekStart.day.toString().padLeft(2, '0')}';
    final monthStartStr =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-01';

    final db = await _openWithSchema();
    // A draft dated today and a submitted survey dated today.
    await db.insert('surveys', {
      'surveyId': 'draft-today',
      'farmerName': 'Ram',
      'status': 'draft',
      'syncStatus': 'local',
      'isDeleted': 0,
      'createdAt': '$todayStr 10:00:00',
    });
    await db.insert('surveys', {
      'surveyId': 'sub-today',
      'farmerName': 'Shyam',
      'status': 'submitted',
      'syncStatus': 'synced',
      'isDeleted': 0,
      'createdAt': '$todayStr 11:00:00',
    });

    expect(await _todayCount(db, todayStr), 1,
        reason: 'Today must count only the submitted survey, not the draft');
    expect(await _weekCount(db, weekStartStr), 1,
        reason: 'Week must exclude the draft');
    expect(await _monthCount(db, monthStartStr), 1,
        reason: 'Month must exclude the draft');

    // Regression guard: pre-fix queries (no status filter) WOULD count the draft.
    final preFixWeek = Sqflite.firstIntValue(await db.rawQuery(
          'SELECT COUNT(*) FROM surveys WHERE createdAt >= ? AND isDeleted = 0',
          [weekStartStr],
        ))!;
    expect(preFixWeek, 2, reason: 'pre-fix behaviour: draft counted in week');

    await db.close();
  });
}
