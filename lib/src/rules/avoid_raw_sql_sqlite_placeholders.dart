import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';

import '../many_lints_rule.dart';
import '../type_checker.dart';

class AvoidRawSqlSqlitePlaceholders extends ManyLintsRule {
  static const LintCode code = LintCode(
    'avoid_raw_sql_sqlite_placeholders',
    "Raw Drift SQL uses a SQLite '?' placeholder, which fails on PostgreSQL.",
    correctionMessage:
        'Use a typed Drift query builder instead of raw SQL, or use '
        'dialect-safe bindings.',
  );

  AvoidRawSqlSqlitePlaceholders()
    : super(
        name: 'avoid_raw_sql_sqlite_placeholders',
        description:
            "Warns when raw Drift SQL calls contain '?' parameter placeholders "
            'that break on PostgreSQL.',
      );

  @override
  LintCode get diagnosticCode => code;

  @override
  void registerManyLintsProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    final visitor = _Visitor(this);
    registry.addMethodInvocation(this, visitor);
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  final AvoidRawSqlSqlitePlaceholders rule;

  _Visitor(this.rule);

  static const _rawSqlMethods = {
    'customSelect',
    'customUpdate',
    'customInsert',
    'customStatement',
  };

  static const _driftConnectionChecker = TypeChecker.fromName(
    'DatabaseConnectionUser',
    packageName: 'drift',
  );

  @override
  void visitMethodInvocation(MethodInvocation node) {
    if (!_rawSqlMethods.contains(node.methodName.name)) return;
    if (!_isDriftReceiver(node)) return;

    final args = node.argumentList.arguments;
    if (args.isEmpty) return;

    final firstArg = args.first;
    if (firstArg is! StringLiteral) return;

    final sql = _extractSqlText(firstArg);
    if (sql == null || !_containsQuestionMarkPlaceholder(sql)) return;

    rule.reportAtNode(firstArg);
  }

  bool _isDriftReceiver(MethodInvocation node) {
    final target = node.realTarget;
    if (target != null) {
      final type = target.staticType;
      return type != null && _driftConnectionChecker.isAssignableFromType(type);
    }

    final enclosingClass = node.thisOrAncestorOfType<ClassDeclaration>();
    if (enclosingClass != null) {
      final element = enclosingClass.declaredFragment?.element;
      if (element != null &&
          _driftConnectionChecker.isAssignableFromType(element.thisType)) {
        return true;
      }
    }

    final enclosingMixin = node.thisOrAncestorOfType<MixinDeclaration>();
    if (enclosingMixin != null) {
      final element = enclosingMixin.declaredFragment?.element;
      if (element != null &&
          (_driftConnectionChecker.isAssignableFromType(element.thisType) ||
              element.superclassConstraints.any(
                _driftConnectionChecker.isAssignableFromType,
              ))) {
        return true;
      }
    }

    final enclosingExtension = node
        .thisOrAncestorOfType<ExtensionDeclaration>();
    if (enclosingExtension != null) {
      final extendedType = enclosingExtension.onClause?.extendedType.type;
      if (extendedType != null &&
          _driftConnectionChecker.isAssignableFromType(extendedType)) {
        return true;
      }
    }

    return false;
  }

  static String? _extractSqlText(StringLiteral literal) {
    final plain = literal.stringValue;
    if (plain != null) return plain;

    final buffer = StringBuffer();
    void appendLiteral(StringLiteral part) {
      switch (part) {
        case SimpleStringLiteral(:final value):
          buffer.write(value);
        case AdjacentStrings(:final strings):
          for (final child in strings) {
            appendLiteral(child);
          }
        case StringInterpolation(:final elements):
          for (final element in elements) {
            if (element is InterpolationString) {
              buffer.write(element.value);
            } else {
              buffer.write(' ');
            }
          }
      }
    }

    appendLiteral(literal);
    return buffer.isEmpty ? null : buffer.toString();
  }

  static bool _containsQuestionMarkPlaceholder(String sql) {
    var inSingleQuote = false;
    var inDoubleQuote = false;
    var inLineComment = false;
    var inBlockComment = false;
    String? dollarQuoteTag;

    for (var i = 0; i < sql.length; i++) {
      final ch = sql.codeUnitAt(i);
      final next = i + 1 < sql.length ? sql.codeUnitAt(i + 1) : 0;

      if (inLineComment) {
        if (ch == 0x0A) inLineComment = false;
        continue;
      }
      if (inBlockComment) {
        if (ch == 0x2A && next == 0x2F) {
          inBlockComment = false;
          i++;
        }
        continue;
      }
      if (dollarQuoteTag != null) {
        if (sql.startsWith(dollarQuoteTag, i)) {
          i += dollarQuoteTag.length - 1;
          dollarQuoteTag = null;
        }
        continue;
      }
      if (inSingleQuote) {
        if (ch == 0x27) {
          if (next == 0x27) {
            i++;
          } else {
            inSingleQuote = false;
          }
        }
        continue;
      }
      if (inDoubleQuote) {
        if (ch == 0x22) {
          if (next == 0x22) {
            i++;
          } else {
            inDoubleQuote = false;
          }
        }
        continue;
      }

      if (ch == 0x2D && next == 0x2D) {
        inLineComment = true;
        i++;
      } else if (ch == 0x2F && next == 0x2A) {
        inBlockComment = true;
        i++;
      } else if (ch == 0x27) {
        inSingleQuote = true;
      } else if (ch == 0x22) {
        inDoubleQuote = true;
      } else if (ch == 0x24) {
        final tag = _readDollarQuoteTag(sql, i);
        if (tag != null) {
          dollarQuoteTag = tag;
          i += tag.length - 1;
        }
      } else if (ch == 0x3F) {
        return true;
      }
    }
    return false;
  }

  static String? _readDollarQuoteTag(String sql, int start) {
    final end = sql.indexOf(r'$', start + 1);
    if (end == -1) return null;
    for (var i = start + 1; i < end; i++) {
      final code = sql.codeUnitAt(i);
      final isLetter =
          (code >= 0x41 && code <= 0x5A) ||
          (code >= 0x61 && code <= 0x7A) ||
          code == 0x5F;
      final isDigit = code >= 0x30 && code <= 0x39;
      if (!isLetter && !(isDigit && i > start + 1)) return null;
    }
    return sql.substring(start, end + 1);
  }
}
