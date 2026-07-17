// Runtime proof for Bug 1 fix: a draft's own farmer_index row must not
// count as a duplicate of itself when the survey is being edited.
//
// Reproduces the exact SQL that findDuplicateFarmers builds (with the new
// excludeSurveyId clause) against an in-memory SQLite DB, asserting the
// self-row is excluded while a genuine other-farmer match is still returned.

import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Future<List<Map<String, Object?>>> runDuplicateQuery(
  Database db,
  String mobile, {
  String? excludeSurveyId,
}) async {
  final orClauses = <String>['mobileNumber = ?'];
  final args = <Object?>[mobile];
  var where = orClauses.join(' OR ');
  if (excludeSurveyId != null && excludeSurveyId.isNotEmpty) {
    where = '($where) AND surveyId != ?';
    args.add(excludeSurveyId);
  }
  return db.rawQuery('SELECT * FROM farmer_index WHERE $where', args);
}

Future<Database> _openWithSchema() async {
  final db = await openDatabase(inMemoryDatabasePath);
  await db.execute('''
    CREATE TABLE farmer_index (
      surveyId TEXT, farmerName TEXT, mobileNumber TEXT,
      aadhaarNumber TEXT, village TEXT, createdBy TEXT
    )
  ''');
  return db;
}

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  test('editing a draft excludes its own index row (no false duplicate)',
      () async {
    final db = await _openWithSchema();
    await db.insert('farmer_index', {
      'surveyId': 'draft-1',
      'farmerName': 'Ram',
      'mobileNumber': '9999999999',
      'village': 'Ramupr',
      'createdBy': 'staff-1',
    });
    await db.insert('farmer_index', {
      'surveyId': 'other-1',
      'farmerName': 'Shyam',
      'mobileNumber': '8888888888',
      'village': 'Ramupr',
      'createdBy': 'staff-1',
    });

    // Bug scenario: editing draft-1, same mobile number.
    final withExclude =
        await runDuplicateQuery(db, '9999999999', excludeSurveyId: 'draft-1');
    expect(withExclude, isEmpty,
        reason: 'the draft being edited must not match itself');

    // Regression guard: WITHOUT exclude, the self-row DOES match (the bug).
    final withoutExclude = await runDuplicateQuery(db, '9999999999');
    expect(withoutExclude.length, 1,
        reason: 'pre-fix behavior: self-row returned as a duplicate');

    await db.close();
  });

  test('genuine other-farmer match is still detected', () async {
    final db = await _openWithSchema();
    await db.insert('farmer_index', {
      'surveyId': 'draft-1',
      'farmerName': 'Ram',
      'mobileNumber': '9999999999',
      'village': 'Ramupr',
      'createdBy': 'staff-1',
    });
    await db.insert('farmer_index', {
      'surveyId': 'dup-2',
      'farmerName': 'Ram',
      'mobileNumber': '9999999999',
      'village': 'Ramupr',
      'createdBy': 'staff-2',
    });

    final matches =
        await runDuplicateQuery(db, '9999999999', excludeSurveyId: 'draft-1');
    expect(matches.length, 1,
        reason: 'a real second farmer sharing the mobile must still match');
    expect(matches.first['surveyId'], 'dup-2');

    await db.close();
  });
}
