// ignore_for_file: unused_local_variable

import 'package:riverpod/riverpod.dart';

// avoid_async_in_bare_provider
//
// Avoid async logic inside bare Provider, FutureProvider, or StreamProvider
// bodies. Move async orchestration into an AsyncNotifier or StreamNotifier.

// ❌ Bad: async body in bare FutureProvider
final badUserProvider = FutureProvider<String>(
  // LINT: Move async logic into an AsyncNotifier
  (ref) async => 'alice',
);

// ❌ Bad: async* body in bare StreamProvider
final badItemsProvider = StreamProvider<int>(
  // LINT: Move stream orchestration into a StreamNotifier
  (ref) async* {
    yield 1;
  },
);

// ✅ Good: synchronous delegation to a repository or notifier
Future<String> _fetchUser() => .value('alice');

final goodUserProvider = FutureProvider<String>((ref) => _fetchUser());

class GoodUserNotifier extends AsyncNotifier<String> {
  @override
  Future<String> build() async => 'alice';
}

final goodUserNotifierProvider =
    AsyncNotifierProvider<GoodUserNotifier, String>(GoodUserNotifier.new);
