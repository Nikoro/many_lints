import 'package:many_lints/src/rules/avoid_raw_sql_sqlite_placeholders.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import 'many_lints_rule_test_base.dart';

void main() {
  defineReflectiveSuite(
    () => defineReflectiveTests(AvoidRawSqlSqlitePlaceholdersTest),
  );
}

@reflectiveTest
class AvoidRawSqlSqlitePlaceholdersTest extends ManyLintsRuleTest {
  @override
  void setUp() {
    rule = AvoidRawSqlSqlitePlaceholders();
    newPackage('drift').addFile('lib/drift.dart', r'''
abstract class DatabaseConnectionUser {
  Object customSelect(String query, {List<Object> variables = const []});
  Future<int> customUpdate(String query, {List<Object> variables = const []});
  Future<int> customInsert(String query, {List<Object> variables = const []});
  Future<void> customStatement(String statement, [List<Object?>? args]);
}

class AppDatabase extends DatabaseConnectionUser {
  @override
  Object customSelect(String query, {List<Object> variables = const []}) =>
      Object();

  @override
  Future<int> customUpdate(
    String query, {
    List<Object> variables = const [],
  }) async => 0;

  @override
  Future<int> customInsert(
    String query, {
    List<Object> variables = const [],
  }) async => 0;

  @override
  Future<void> customStatement(String statement, [List<Object?>? args]) async {}
}
''');
    super.setUp();
  }

  Future<void> test_questionMarkInCustomUpdate() async {
    await assertDiagnostics(
      r'''
import 'package:drift/drift.dart';

Future<void> bump(AppDatabase db) async {
  await db.customUpdate('UPDATE items SET count = count + 1 WHERE id = ?');
}
''',
      [lint(102, 49)],
    );
  }

  Future<void> test_questionMarkInCustomInsertAndStatement() async {
    await assertDiagnostics(
      r'''
import 'package:drift/drift.dart';

Future<void> run(AppDatabase db) async {
  await db.customInsert('INSERT INTO items(id) VALUES (?)');
  await db.customStatement('DELETE FROM items WHERE id = ?');
}
''',
      [lint(101, 34), lint(165, 32)],
    );
  }

  Future<void> test_questionMarkInAdjacentStrings() async {
    await assertDiagnostics(
      r'''
import 'package:drift/drift.dart';

Future<void> bump(AppDatabase db) async {
  await db.customUpdate(
    'UPDATE items SET count = count + 1 '
    'WHERE expires_at > ?',
  );
}
''',
      [lint(107, 64)],
    );
  }

  Future<void> test_questionMarkInInterpolatedString() async {
    await assertDiagnostics(
      r'''
import 'package:drift/drift.dart';

Future<void> bump(AppDatabase db, String table) async {
  await db.customUpdate('UPDATE $table SET count = count + 1 WHERE id = ?');
}
''',
      [lint(116, 50)],
    );
  }

  Future<void> test_questionMarkInsideDatabaseSubclass() async {
    await assertDiagnostics(
      r'''
import 'package:drift/drift.dart';

class MyDb extends AppDatabase {
  Object readById() => customSelect('SELECT * FROM items WHERE id = ?');
}
''',
      [lint(105, 34)],
    );
  }

  Future<void> test_questionMarkInsideExtensionAndMixin() async {
    await assertDiagnostics(
      r'''
import 'package:drift/drift.dart';

extension DbExt on AppDatabase {
  Object readExt() => customSelect('SELECT * FROM items WHERE id = ?');
}

mixin DbMixin on AppDatabase {
  Object readMixin() => customSelect('SELECT * FROM items WHERE id = ?');
}
''',
      [lint(104, 34), lint(212, 34)],
    );
  }

  Future<void>
  test_questionMarkInsideSqlStringLiteralAndEscapedQuoteIgnored() async {
    await assertNoDiagnostics(r'''
import 'package:drift/drift.dart';

void read(AppDatabase db) {
  db.customSelect("SELECT * FROM items WHERE label = 'it''s ready?'");
}
''');
  }

  Future<void>
  test_questionMarkInsideCommentsDoubleAndDollarQuotesIgnored() async {
    await assertNoDiagnostics(r'''
import 'package:drift/drift.dart';

void read(AppDatabase db) {
  db.customSelect('SELECT "ready?" FROM items -- filter by ?\n');
  db.customSelect('SELECT /* what? */ 1');
  db.customSelect(r'SELECT $$ready?$$, $tag$also ready?$tag$');
}
''');
  }

  Future<void> test_noPlaceholderAllowed() async {
    await assertNoDiagnostics(r'''
import 'package:drift/drift.dart';

void read(AppDatabase db) {
  db.customSelect('SELECT 1 AS changed');
}
''');
  }

  Future<void> test_nonDriftReceiverIgnoredEvenWithSql() async {
    await assertNoDiagnostics(r'''
class LocalSqliteWrapper {
  Future<int> customUpdate(String sql) async => 0;
}

Future<void> bump(LocalSqliteWrapper db) async {
  await db.customUpdate('UPDATE items SET count = 1 WHERE id = ?');
}
''');
  }
}
