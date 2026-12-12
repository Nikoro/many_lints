// ignore_for_file: unused_local_variable

import 'package:drift/drift.dart';

// avoid_raw_sql_sqlite_placeholders
//
// Raw SQL passed to customSelect/customUpdate/customInsert/customStatement
// with SQLite '?' placeholders fails on PostgreSQL.

// ❌ Bad: SQLite '?' placeholder in raw Drift SQL
Future<void> badUpdate(DatabaseConnectionUser db) async {
  await db.customUpdate(
    // LINT: '?' placeholder fails on PostgreSQL
    'UPDATE items SET count = count + 1 WHERE id = ?',
  );
}

// ✅ Good: static SQL without '?' placeholders
void goodSelect(DatabaseConnectionUser db) {
  db.customSelect('SELECT 1 AS changed');
}

// ✅ Good: '?' inside a SQL string literal is ignored
void goodLiteral(DatabaseConnectionUser db) {
  db.customSelect("SELECT * FROM items WHERE label = 'ready?'");
}
