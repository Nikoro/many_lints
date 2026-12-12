---
title: avoid_async_in_bare_provider
description: "Avoid async logic inside a bare Riverpod provider body."
sidebar:
  label: avoid_async_in_bare_provider
---

<span class="rule-badge rule-badge--version">v1.3.0</span>
<span class="rule-badge rule-badge--warning">Warning</span>
<span class="rule-badge rule-badge--category">Riverpod State</span>

Flags `async` and `async*` callback bodies inside bare `Provider`, `FutureProvider`, and `StreamProvider` declarations (including `.autoDispose` and `.family` variants).

## Why use this rule

Putting asynchronous orchestration directly inside a bare `FutureProvider` or `StreamProvider` hides refresh, retry, and error-handling policy in anonymous closures that are hard to reuse or test in isolation. Moving that logic into an `AsyncNotifier` or `StreamNotifier` gives it an explicit class boundary and testable methods.

**See also:** [Riverpod AsyncNotifier](https://riverpod.dev/docs/concepts/providers)

## Don't

```dart
import 'package:riverpod/riverpod.dart';

final userProvider = FutureProvider<String>((ref) async { // LINT
  return 'alice';
});
```

## Do

```dart
import 'package:riverpod/riverpod.dart';

class UserNotifier extends AsyncNotifier<String> {
  @override
  Future<String> build() async => 'alice';
}

final userProvider = AsyncNotifierProvider<UserNotifier, String>(
  UserNotifier.new,
);
```

## Configuration

This rule is in **no preset**. Enable it by name:

```yaml
# many_lints.yaml
rules:
  avoid_async_in_bare_provider: true
```

To skip certain paths, use [per-rule `exclude`](/many_lints/docs/configuration/#excluding-paths-per-rule).

## Related rules

- [`async_value_nullable_pattern`](/many_lints/docs/rules/riverpod-state/async-value-nullable-pattern/) — Matching AsyncValue(:final value?) on a nullable value hides a legitimate null result.
- [`missing_provider_scope`](/many_lints/docs/rules/riverpod-state/missing-provider-scope/) — Flutter applications using Riverpod must have a ProviderScope at the root of the widget tree.
- [`provider_parameters`](/many_lints/docs/rules/riverpod-state/provider-parameters/) — Family provider arguments must have stable equality, or the provider is recreated on every rebuild.
- [`avoid_build_context_in_providers`](/many_lints/docs/rules/riverpod-state/avoid-build-context-in-providers/) — Providers outlive widgets, so they should not receive a BuildContext.
