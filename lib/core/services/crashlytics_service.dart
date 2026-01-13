import 'dart:async';

import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

/// Firebase Crashlytics Service
class CrashlyticsService {
  static final CrashlyticsService _instance = CrashlyticsService._internal();
  factory CrashlyticsService() => _instance;
  CrashlyticsService._internal();

  final FirebaseCrashlytics _crashlytics = FirebaseCrashlytics.instance;

  bool _isInitialized = false;

  /// Initialize Crashlytics service
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      // Enable Crashlytics collection in debug mode for testing
      // In production, this should be controlled by environment variables
      await _crashlytics.setCrashlyticsCollectionEnabled(!kDebugMode);

      // Pass all uncaught errors from the framework to Crashlytics
      FlutterError.onError = _crashlytics.recordFlutterError;

      // Pass all uncaught asynchronous errors that aren't handled by the Flutter framework to Crashlytics
      PlatformDispatcher.instance.onError = (error, stack) {
        _crashlytics.recordError(error, stack);
        return true;
      };

      _isInitialized = true;
      debugPrint('Firebase Crashlytics initialized');
    } catch (e) {
      debugPrint('Failed to initialize Crashlytics: $e');
      rethrow;
    }
  }

  /// Record a caught error
  Future<void> recordError(
    dynamic exception,
    StackTrace? stackTrace, {
    String? reason,
    Iterable<Object> information = const [],
    bool fatal = false,
  }) async {
    try {
      await _crashlytics.recordError(
        exception,
        stackTrace,
        reason: reason,
        information: information,
        fatal: fatal,
      );
    } catch (e) {
      debugPrint('Failed to record error: $e');
    }
  }

  /// Record a non-fatal error
  Future<void> recordFlutterError(FlutterErrorDetails details) async {
    try {
      await _crashlytics.recordFlutterError(details);
    } catch (e) {
      debugPrint('Failed to record Flutter error: $e');
    }
  }

  /// Set user identifier
  Future<void> setUserIdentifier(String identifier) async {
    try {
      await _crashlytics.setUserIdentifier(identifier);
    } catch (e) {
      debugPrint('Failed to set user identifier: $e');
    }
  }

  /// Set custom key-value pairs
  Future<void> setCustomKey(String key, dynamic value) async {
    try {
      await _crashlytics.setCustomKey(key, value);
    } catch (e) {
      debugPrint('Failed to set custom key: $e');
    }
  }

  /// Set multiple custom keys
  Future<void> setCustomKeys(Map<String, dynamic> keys) async {
    try {
      for (final entry in keys.entries) {
        await _crashlytics.setCustomKey(entry.key, entry.value);
      }
    } catch (e) {
      debugPrint('Failed to set custom keys: $e');
    }
  }

  /// Log a message
  Future<void> log(String message) async {
    try {
      await _crashlytics.log(message);
    } catch (e) {
      debugPrint('Failed to log message: $e');
    }
  }

  /// Add breadcrumb for debugging
  void addBreadcrumb(String message) {
    try {
      _crashlytics.log('Breadcrumb: $message');
    } catch (e) {
      debugPrint('Failed to add breadcrumb: $e');
    }
  }

  /// Run a function with error tracking
  Future<T> runWithCrashlytics<T>(
    Future<T> Function() function, {
    String? operation,
  }) async {
    try {
      if (operation != null) {
        addBreadcrumb('Starting operation: $operation');
      }
      final result = await function();
      if (operation != null) {
        addBreadcrumb('Completed operation: $operation');
      }
      return result;
    } catch (e, stackTrace) {
      await recordError(
        e,
        stackTrace,
        reason: operation != null ? 'Failed operation: $operation' : null,
      );
      rethrow;
    }
  }

  /// Check if Crashlytics is initialized
  bool get isInitialized => _isInitialized;

  /// Get Crashlytics instance for advanced usage
  FirebaseCrashlytics get crashlytics => _crashlytics;
}

/// Extension methods for easier error tracking
extension CrashlyticsExtensions on Object {
  /// Record this object as an error in Crashlytics
  Future<void> recordError([
    StackTrace? stackTrace,
    String? reason,
    Iterable<Object> information = const [],
    bool fatal = false,
  ]) {
    return CrashlyticsService().recordError(
      this,
      stackTrace,
      reason: reason,
      information: information,
      fatal: fatal,
    );
  }
}

/// Global error handler utility
class ErrorHandler {
  static void handleError(
    dynamic error,
    StackTrace? stackTrace, {
    String? context,
    Map<String, dynamic>? additionalData,
  }) {
    // Log to console in debug mode
    if (kDebugMode) {
      debugPrint('Error: $error');
      if (stackTrace != null) {
        debugPrint('StackTrace: $stackTrace');
      }
      if (context != null) {
        debugPrint('Context: $context');
      }
    }

    // Record in Crashlytics
    CrashlyticsService().recordError(
      error,
      stackTrace,
      reason: context,
      information:
          additionalData?.entries.map((e) => '${e.key}: ${e.value}') ?? [],
    );
  }

  static Future<T> wrapAsync<T>(
    Future<T> Function() operation, {
    String? context,
    Map<String, dynamic>? additionalData,
  }) async {
    try {
      return await CrashlyticsService().runWithCrashlytics(
        operation,
        operation: context,
      );
    } catch (e, stackTrace) {
      handleError(
        e,
        stackTrace,
        context: context,
        additionalData: additionalData,
      );
      rethrow;
    }
  }
}
