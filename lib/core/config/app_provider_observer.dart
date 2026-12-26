import 'package:flutter/foundation.dart' show debugPrint, kDebugMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Observes Riverpod provider failures in debug builds without logging tokens
/// or sensitive financial payloads.
final class AppProviderObserver extends ProviderObserver {
  const AppProviderObserver();

  @override
  void providerDidFail(
    ProviderObserverContext context,
    Object error,
    StackTrace stackTrace,
  ) {
    if (!kDebugMode) {
      return;
    }
    final providerName =
        context.provider.name ?? context.provider.runtimeType.toString();
    debugPrint('[Riverpod] Provider "$providerName" failed: $error');
  }
}
