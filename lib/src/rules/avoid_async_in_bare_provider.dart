import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/error/error.dart';

import '../many_lints_rule.dart';
import '../riverpod_type_checkers.dart';

class AvoidAsyncInBareProvider extends ManyLintsRule {
  static const LintCode code = LintCode(
    'avoid_async_in_bare_provider',
    'Avoid async logic inside a bare Riverpod provider body.',
    correctionMessage:
        'Move asynchronous orchestration into an AsyncNotifier or StreamNotifier '
        'class.',
  );

  AvoidAsyncInBareProvider()
    : super(
        name: 'avoid_async_in_bare_provider',
        description:
            'Warns when a bare Provider, FutureProvider, or StreamProvider '
            'uses an async or async* callback body.',
      );

  @override
  LintCode get diagnosticCode => code;

  @override
  void registerManyLintsProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    final visitor = _Visitor(this);
    registry.addInstanceCreationExpression(this, visitor);
    registry.addMethodInvocation(this, visitor);
    registry.addFunctionExpressionInvocation(this, visitor);
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  final AvoidAsyncInBareProvider rule;

  _Visitor(this.rule);

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    final type = node.staticType;
    if (type == null || !bareProviderChecker.isExactlyType(type)) return;
    _checkCallback(node.argumentList);
  }

  @override
  void visitFunctionExpressionInvocation(FunctionExpressionInvocation node) {
    final functionType = node.function.staticType;
    if (functionType == null) return;
    if (familyChecker.isAssignableFromType(functionType)) return;
    if (!bareProviderBuilderChecker.isExactlyType(functionType)) return;
    _checkCallback(node.argumentList);
  }

  @override
  void visitMethodInvocation(MethodInvocation node) {
    final resultType = node.staticType;
    if (resultType == null || !bareProviderChecker.isExactlyType(resultType)) {
      return;
    }

    final targetType = node.target?.staticType;
    if (targetType != null && familyChecker.isAssignableFromType(targetType)) {
      return;
    }

    final element = node.methodName.element;
    final isBuilderCall =
        targetType != null &&
        bareProviderBuilderChecker.isExactlyType(targetType);
    final isDirectConstructor = element is ConstructorElement;
    final isStaticOnBareProvider =
        element is MethodElement &&
        element.isStatic &&
        element.enclosingElement is InterfaceElement &&
        bareProviderChecker.isExactly(element.enclosingElement!);

    if (!isBuilderCall && !isDirectConstructor && !isStaticOnBareProvider) {
      return;
    }

    _checkCallback(node.argumentList);
  }

  void _checkCallback(ArgumentList argumentList) {
    final args = argumentList.arguments;
    if (args.isEmpty) return;

    final firstArg = args.first;
    if (firstArg is! FunctionExpression) return;
    if (!firstArg.body.isAsynchronous) return;

    rule.reportAtNode(firstArg);
  }
}
