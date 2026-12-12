import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/element/element.dart';

import './type_checker.dart';

const riverpodAnnotationChecker = TypeChecker.fromName(
  'Riverpod',
  packageName: 'riverpod_annotation',
);

bool hasRiverpodAnnotation(AnnotatedNode node) {
  return node.metadata.any((annotation) {
    final element = annotation.element;
    // Edge case: `@riverpod` and `@Riverpod()` both resolve to an executable returning Riverpod
    if (element is! ExecutableElement) return false;
    return riverpodAnnotationChecker.isExactlyType(element.returnType);
  });
}

const riverpodRefChecker = TypeChecker.any([
  TypeChecker.fromName('WidgetRef', packageName: 'flutter_riverpod'),
  TypeChecker.fromName('WidgetRef', packageName: 'hooks_riverpod'),
  TypeChecker.fromName('Ref', packageName: 'flutter_riverpod'),
  TypeChecker.fromName('Ref', packageName: 'riverpod'),
]);

const consumerWidgetChecker = TypeChecker.any([
  TypeChecker.fromName('ConsumerWidget', packageName: 'flutter_riverpod'),
  TypeChecker.fromName('HookConsumerWidget', packageName: 'hooks_riverpod'),
]);

const consumerStateChecker = TypeChecker.any([
  TypeChecker.fromName('ConsumerState', packageName: 'flutter_riverpod'),
  TypeChecker.fromName('HookConsumerState', packageName: 'hooks_riverpod'),
]);

const consumerStatefulWidgetChecker = TypeChecker.fromName(
  'ConsumerStatefulWidget',
  packageName: 'flutter_riverpod',
);

const consumerChecker = TypeChecker.any([
  consumerWidgetChecker,
  consumerStateChecker,
]);

const notifierChecker = TypeChecker.any([
  TypeChecker.fromName('Notifier', packageName: 'riverpod'),
  TypeChecker.fromName('AsyncNotifier', packageName: 'riverpod'),
]);

const asyncValueNullablePatternChecker = TypeChecker.any([
  TypeChecker.fromName('AsyncValue', packageName: 'riverpod'),
  TypeChecker.fromName('AsyncLoading', packageName: 'riverpod'),
  TypeChecker.fromName('AsyncError', packageName: 'riverpod'),
]);

const familyChecker = TypeChecker.fromName('Family', packageName: 'riverpod');

const providerBaseChecker = TypeChecker.any([
  TypeChecker.fromName('ProviderBase', packageName: 'riverpod'),
  familyChecker,
]);

const providerScopeChecker = TypeChecker.any([
  TypeChecker.fromName('ProviderScope', packageName: 'flutter_riverpod'),
  TypeChecker.fromName(
    'UncontrolledProviderScope',
    packageName: 'flutter_riverpod',
  ),
]);

const bareProviderChecker = TypeChecker.any([
  TypeChecker.fromName('Provider', packageName: 'riverpod'),
  TypeChecker.fromName('AutoDisposeProvider', packageName: 'riverpod'),
  TypeChecker.fromName('ProviderFamily', packageName: 'riverpod'),
  TypeChecker.fromName('AutoDisposeProviderFamily', packageName: 'riverpod'),
  TypeChecker.fromName('FutureProvider', packageName: 'riverpod'),
  TypeChecker.fromName('AutoDisposeFutureProvider', packageName: 'riverpod'),
  TypeChecker.fromName('FutureProviderFamily', packageName: 'riverpod'),
  TypeChecker.fromName(
    'AutoDisposeFutureProviderFamily',
    packageName: 'riverpod',
  ),
  TypeChecker.fromName('StreamProvider', packageName: 'riverpod'),
  TypeChecker.fromName('AutoDisposeStreamProvider', packageName: 'riverpod'),
  TypeChecker.fromName('StreamProviderFamily', packageName: 'riverpod'),
  TypeChecker.fromName(
    'AutoDisposeStreamProviderFamily',
    packageName: 'riverpod',
  ),
  TypeChecker.fromName('Provider', packageName: 'flutter_riverpod'),
  TypeChecker.fromName('AutoDisposeProvider', packageName: 'flutter_riverpod'),
  TypeChecker.fromName('FutureProvider', packageName: 'flutter_riverpod'),
  TypeChecker.fromName(
    'AutoDisposeFutureProvider',
    packageName: 'flutter_riverpod',
  ),
  TypeChecker.fromName('StreamProvider', packageName: 'flutter_riverpod'),
  TypeChecker.fromName(
    'AutoDisposeStreamProvider',
    packageName: 'flutter_riverpod',
  ),
  TypeChecker.fromName('Provider', packageName: 'hooks_riverpod'),
  TypeChecker.fromName('AutoDisposeProvider', packageName: 'hooks_riverpod'),
  TypeChecker.fromName('FutureProvider', packageName: 'hooks_riverpod'),
  TypeChecker.fromName(
    'AutoDisposeFutureProvider',
    packageName: 'hooks_riverpod',
  ),
  TypeChecker.fromName('StreamProvider', packageName: 'hooks_riverpod'),
  TypeChecker.fromName(
    'AutoDisposeStreamProvider',
    packageName: 'hooks_riverpod',
  ),
]);

const bareProviderBuilderChecker = TypeChecker.any([
  TypeChecker.fromName('ProviderBuilder', packageName: 'riverpod'),
  TypeChecker.fromName('AutoDisposeProviderBuilder', packageName: 'riverpod'),
  TypeChecker.fromName('ProviderFamilyBuilder', packageName: 'riverpod'),
  TypeChecker.fromName(
    'AutoDisposeProviderFamilyBuilder',
    packageName: 'riverpod',
  ),
  TypeChecker.fromName('FutureProviderBuilder', packageName: 'riverpod'),
  TypeChecker.fromName(
    'AutoDisposeFutureProviderBuilder',
    packageName: 'riverpod',
  ),
  TypeChecker.fromName('FutureProviderFamilyBuilder', packageName: 'riverpod'),
  TypeChecker.fromName(
    'AutoDisposeFutureProviderFamilyBuilder',
    packageName: 'riverpod',
  ),
  TypeChecker.fromName('StreamProviderBuilder', packageName: 'riverpod'),
  TypeChecker.fromName(
    'AutoDisposeStreamProviderBuilder',
    packageName: 'riverpod',
  ),
  TypeChecker.fromName('StreamProviderFamilyBuilder', packageName: 'riverpod'),
  TypeChecker.fromName(
    'AutoDisposeStreamProviderFamilyBuilder',
    packageName: 'riverpod',
  ),
  TypeChecker.fromName('ProviderBuilder', packageName: 'flutter_riverpod'),
  TypeChecker.fromName(
    'AutoDisposeProviderBuilder',
    packageName: 'flutter_riverpod',
  ),
  TypeChecker.fromName(
    'FutureProviderBuilder',
    packageName: 'flutter_riverpod',
  ),
  TypeChecker.fromName(
    'AutoDisposeFutureProviderBuilder',
    packageName: 'flutter_riverpod',
  ),
  TypeChecker.fromName(
    'StreamProviderBuilder',
    packageName: 'flutter_riverpod',
  ),
  TypeChecker.fromName(
    'AutoDisposeStreamProviderBuilder',
    packageName: 'flutter_riverpod',
  ),
]);
