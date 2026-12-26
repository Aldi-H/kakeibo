import 'package:flutter/foundation.dart' show protected;
import 'package:kakeibo/core/exceptions/app_exception.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Base class for Supabase-backed repositories ensuring consistent error
/// mapping across all data sources.
abstract base class BaseSupabaseRepository {
  const BaseSupabaseRepository(this.client);

  @protected
  final SupabaseClient client;

  /// Executes [action] and converts any thrown error via [mapSupabaseError].
  @protected
  Future<T> guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(mapSupabaseError(error), stackTrace);
    }
  }
}
