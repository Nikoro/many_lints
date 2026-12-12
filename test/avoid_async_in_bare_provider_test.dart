import 'package:many_lints/src/rules/avoid_async_in_bare_provider.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import 'many_lints_rule_test_base.dart';

void main() {
  defineReflectiveSuite(
    () => defineReflectiveTests(AvoidAsyncInBareProviderTest),
  );
}

@reflectiveTest
class AvoidAsyncInBareProviderTest extends ManyLintsRuleTest {
  @override
  void setUp() {
    rule = AvoidAsyncInBareProvider();
    newPackage('riverpod').addFile('lib/riverpod.dart', r'''
class Ref {}

class Family {}

class Provider<T> {
  Provider(T Function(Ref ref) create);
  static const autoDispose = AutoDisposeProviderBuilder();
  static const family = ProviderFamilyBuilder();
}

class AutoDisposeProvider<T> {
  AutoDisposeProvider(T Function(Ref ref) create);
}

class ProviderFamily<T, Arg> extends Family {
  ProviderFamily(T Function(Ref ref, Arg arg) create);
  Provider<T> call(Arg arg) => Provider((ref) => throw UnimplementedError());
}

class AutoDisposeProviderFamily<T, Arg> extends Family {
  AutoDisposeProviderFamily(T Function(Ref ref, Arg arg) create);
  AutoDisposeProvider<T> call(Arg arg) =>
      AutoDisposeProvider((ref) => throw UnimplementedError());
}

class AutoDisposeProviderBuilder {
  const AutoDisposeProviderBuilder();
  AutoDisposeProvider<T> call<T>(T Function(Ref ref) create) =>
      AutoDisposeProvider(create);
  AutoDisposeProviderFamilyBuilder get family =>
      const AutoDisposeProviderFamilyBuilder();
}

class ProviderFamilyBuilder {
  const ProviderFamilyBuilder();
  ProviderFamily<T, Arg> call<T, Arg>(T Function(Ref ref, Arg arg) create) =>
      ProviderFamily(create);
}

class AutoDisposeProviderFamilyBuilder {
  const AutoDisposeProviderFamilyBuilder();
  AutoDisposeProviderFamily<T, Arg> call<T, Arg>(
    T Function(Ref ref, Arg arg) create,
  ) => AutoDisposeProviderFamily(create);
}

class FutureProvider<T> {
  FutureProvider(Future<T> Function(Ref ref) create);
  static const autoDispose = AutoDisposeFutureProviderBuilder();
  static const family = FutureProviderFamilyBuilder();
}

class AutoDisposeFutureProvider<T> {
  AutoDisposeFutureProvider(Future<T> Function(Ref ref) create);
}

class FutureProviderFamily<T, Arg> extends Family {
  FutureProviderFamily(Future<T> Function(Ref ref, Arg arg) create);
  FutureProvider<T> call(Arg arg) =>
      FutureProvider((ref) => throw UnimplementedError());
}

class AutoDisposeFutureProviderFamily<T, Arg> extends Family {
  AutoDisposeFutureProviderFamily(Future<T> Function(Ref ref, Arg arg) create);
  AutoDisposeFutureProvider<T> call(Arg arg) =>
      AutoDisposeFutureProvider((ref) => throw UnimplementedError());
}

class AutoDisposeFutureProviderBuilder {
  const AutoDisposeFutureProviderBuilder();
  AutoDisposeFutureProvider<T> call<T>(Future<T> Function(Ref ref) create) =>
      AutoDisposeFutureProvider(create);
  AutoDisposeFutureProviderFamilyBuilder get family =>
      const AutoDisposeFutureProviderFamilyBuilder();
}

class FutureProviderFamilyBuilder {
  const FutureProviderFamilyBuilder();
  FutureProviderFamily<T, Arg> call<T, Arg>(
    Future<T> Function(Ref ref, Arg arg) create,
  ) => FutureProviderFamily(create);
}

class AutoDisposeFutureProviderFamilyBuilder {
  const AutoDisposeFutureProviderFamilyBuilder();
  AutoDisposeFutureProviderFamily<T, Arg> call<T, Arg>(
    Future<T> Function(Ref ref, Arg arg) create,
  ) => AutoDisposeFutureProviderFamily(create);
}

class StreamProvider<T> {
  StreamProvider(Stream<T> Function(Ref ref) create);
  static const autoDispose = AutoDisposeStreamProviderBuilder();
}

class AutoDisposeStreamProvider<T> {
  AutoDisposeStreamProvider(Stream<T> Function(Ref ref) create);
}

class AutoDisposeStreamProviderBuilder {
  const AutoDisposeStreamProviderBuilder();
  AutoDisposeStreamProvider<T> call<T>(Stream<T> Function(Ref ref) create) =>
      AutoDisposeStreamProvider(create);
}
''');
    super.setUp();
  }

  Future<void> test_asyncProvider() async {
    await assertDiagnostics(
      r'''
import 'package:riverpod/riverpod.dart';

final taskProvider = Provider<Future<String>>((ref) async {
  return 'alice';
});
''',
      [lint(88, 33)],
    );
  }

  Future<void> test_asyncFutureProvider() async {
    await assertDiagnostics(
      r'''
import 'package:riverpod/riverpod.dart';

final userProvider = FutureProvider<String>((ref) async {
  return 'alice';
});
''',
      [lint(86, 33)],
    );
  }

  Future<void> test_asyncAutoDisposeFutureProvider() async {
    await assertDiagnostics(
      r'''
import 'package:riverpod/riverpod.dart';

final userProvider = FutureProvider.autoDispose<String>((ref) async {
  return 'alice';
});
''',
      [lint(98, 33)],
    );
  }

  Future<void> test_asyncFamilyFutureProvider() async {
    await assertDiagnostics(
      r'''
import 'package:riverpod/riverpod.dart';

final userProvider = FutureProvider.family<String, int>((ref, id) async {
  return '$id';
});
''',
      [lint(98, 35)],
    );
  }

  Future<void> test_asyncAutoDisposeFamilyFutureProvider() async {
    await assertDiagnostics(
      r'''
import 'package:riverpod/riverpod.dart';

final userProvider =
    FutureProvider.autoDispose.family<String, int>((ref, id) async {
  return '$id';
});
''',
      [lint(114, 35)],
    );
  }

  Future<void> test_asyncStarStreamProvider() async {
    await assertDiagnostics(
      r'''
import 'package:riverpod/riverpod.dart';

final itemsProvider = StreamProvider<int>((ref) async* {
  yield 1;
});
''',
      [lint(84, 27)],
    );
  }

  Future<void> test_syncForwardingFutureProvider() async {
    await assertNoDiagnostics(r'''
import 'package:riverpod/riverpod.dart';

Future<String> fetchUser() => Future.value('alice');

final userProvider = FutureProvider<String>((ref) => fetchUser());
''');
  }

  Future<void> test_syncForwardingStreamProvider() async {
    await assertNoDiagnostics(r'''
import 'package:riverpod/riverpod.dart';

external Stream<int> watchItems();

final itemsProvider = StreamProvider<int>((ref) => watchItems());
''');
  }

  Future<void> test_helperReturningProviderWithAsyncArgIgnored() async {
    await assertNoDiagnostics(r'''
import 'package:riverpod/riverpod.dart';

FutureProvider<String> buildProvider(Future<String> Function() load) =>
    FutureProvider<String>((ref) => load());

final userProvider = buildProvider(() async => 'alice');
''');
  }

  Future<void> test_callingExistingFamilyWithAsyncArgIgnored() async {
    await assertNoDiagnostics(r'''
import 'package:riverpod/riverpod.dart';

final myFamily = FutureProvider.family<String, Future<String> Function()>(
  (ref, load) => load(),
);

final invoked = myFamily(() async => 'alice');
final invokedExplicit = myFamily.call(() async => 'alice');
''');
  }

  Future<void> test_nonRiverpodFutureProviderIgnored() async {
    await assertNoDiagnostics(r'''
class FutureProvider<T> {
  FutureProvider(Future<T> Function() create);
}

final localProvider = FutureProvider<String>(() async => 'ok');
''');
  }
}
