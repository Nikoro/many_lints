---
title: avoid_raw_sql_sqlite_placeholders
description: "Avoid SQLite '?' placeholders in raw Drift SQL queries."
sidebar:
  label: avoid_raw_sql_sqlite_placeholders
---

<span class="rule-badge rule-badge--version">v1.3.0</span>
<span class="rule-badge rule-badge--warning">Warning</span>
<span class="rule-badge rule-badge--category">Code Quality</span>

Flags `?` parameter placeholders in raw SQL strings passed to Drift's `customSelect`, `customUpdate`, `customInsert`, or `customStatement`.

## Why use this rule

Drift's typed query builders translate parameter bindings to `?` on SQLite and `$1`, `$2`, ... on PostgreSQL. Raw SQL passed to `customUpdate` or `customSelect` is sent as-is: a `?` placeholder passes SQLite unit tests and fails with a syntax error on PostgreSQL.

**See also:** [Drift custom queries](https://drift.simonbinder.eu/dart_api/select/#custom-select-statements)

## Don't

```dart
import 'package:drift/drift.dart';

Future<void> bump(DatabaseConnectionUser db, String id) async {
  await db.customUpdate(
    'UPDATE items SET count = count + 1 WHERE id = ?', // LINT
    variables: [Variable(id)],
  );
}
```

## Do

Use Drift's typed query builder so parameter placeholders are generated for the active SQL dialect:

```dart
import 'package:drift/drift.dart';

Future<void> bump(AppDatabase db, String id) async {
  await (db.update(db.items)..where((t) => t.id.equals(id))).write(
    ItemsCompanion.custom(count: db.items.count + const Constant(1)),
  );
}
```

## Configuration

This rule is in **no preset**. Enable it by name:

```yaml
# many_lints.yaml
rules:
  avoid_raw_sql_sqlite_placeholders: true
```

To skip certain paths, use [per-rule `exclude`](/many_lints/docs/configuration/#excluding-paths-per-rule).

## Related rules

- [`avoid_accessing_other_classes_private_members`](/many_lints/docs/rules/code-quality/avoid-accessing-other-classes-private-members/) — Make the underscore mean what everyone reads it as.
- [`avoid_commented_out_code`](/many_lints/docs/rules/code-quality/avoid-commented-out-code/) — Detect and flag commented-out code.
- [`avoid_complex_conditions`](/many_lints/docs/rules/code-quality/avoid-complex-conditions/) — Keep boolean conditions within an operand budget.
- [`avoid_deep_nesting`](/many_lints/docs/rules/code-quality/avoid-deep-nesting/) — Keep control flow within a nesting budget.
