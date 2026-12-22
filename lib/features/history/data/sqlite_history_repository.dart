import 'dart:convert';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../../calculators/domain/entities/calculator.dart';
import '../domain/saved_calculation.dart';

class SqliteHistoryRepository implements HistoryRepository {
  /// Both are replaceable in tests.
  SqliteHistoryRepository({this._factory, this._path});

  static const fileName = 'indian_money.db';
  static const _table = 'calculations';

  final DatabaseFactory? _factory;
  final String? _path;
  Future<Database>? _opening;

  Future<Database> _database() async {
    final opening = _opening ??= _open();
    try {
      return await opening;
    } on Object {
      // Try again next time instead of keeping the failure.
      _opening = null;
      rethrow;
    }
  }

  Future<Database> _open() async {
    final factory = _factory ?? databaseFactory;
    final path = _path ?? p.join(await factory.getDatabasesPath(), fileName);
    return factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, version) async {
          await db.execute('''
            CREATE TABLE $_table (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              calculator TEXT NOT NULL,
              inputs TEXT NOT NULL,
              result_label TEXT NOT NULL,
              result_value TEXT NOT NULL,
              updated_at INTEGER NOT NULL,
              name TEXT
            )
          ''');
          await db.execute(
            'CREATE INDEX ${_table}_updated ON $_table (updated_at DESC)',
          );
        },
      ),
    );
  }

  @override
  Future<List<SavedCalculation>> load() async {
    final db = await _database();
    final rows = await db.query(_table, orderBy: 'updated_at DESC, id DESC');
    return [for (final row in rows) ?_read(row)];
  }

  @override
  Future<int> put(SavedCalculation calculation) async {
    final db = await _database();
    return db.insert(_table, {
      'id': ?calculation.id,
      'calculator': calculation.calculator.slug,
      'inputs': jsonEncode(calculation.values),
      'result_label': calculation.resultLabel,
      'result_value': calculation.resultValue,
      'updated_at': calculation.updatedAt.millisecondsSinceEpoch,
      'name': calculation.name,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  @override
  Future<void> delete(int id) async {
    final db = await _database();
    await db.delete(_table, where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<void> trimHistory({required int keep}) async {
    final db = await _database();
    await db.execute(
      'DELETE FROM $_table WHERE name IS NULL AND id NOT IN '
      '(SELECT id FROM $_table WHERE name IS NULL '
      'ORDER BY updated_at DESC, id DESC LIMIT ?)',
      [keep],
    );
  }

  Future<void> close() async => (await _opening)?.close();

  /// Null for a damaged row or a calculator this version doesn't have.
  static SavedCalculation? _read(Map<String, Object?> row) {
    final calculator = CalculatorId.fromSlug('${row['calculator']}');
    if (calculator == null) return null;
    try {
      final inputs = jsonDecode('${row['inputs']}');
      if (inputs is! Map<String, Object?>) return null;
      return SavedCalculation(
        id: row['id'] as int?,
        calculator: calculator,
        values: inputs.map((key, value) => MapEntry(key, '$value')),
        resultLabel: '${row['result_label']}',
        resultValue: '${row['result_value']}',
        updatedAt: DateTime.fromMillisecondsSinceEpoch(
          row['updated_at']! as int,
        ),
        name: row['name'] as String?,
      );
    } on FormatException {
      return null;
    }
  }
}
