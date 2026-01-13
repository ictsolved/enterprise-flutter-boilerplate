import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'widgets.dart';
import '../services/crashlytics_service.dart';

/// Error boundary widget that catches and handles errors in its child subtree
class ErrorBoundary extends StatefulWidget {
  /// The child widget to wrap with error handling
  final Widget child;

  /// Custom error widget to show when an error occurs
  final Widget Function(FlutterErrorDetails error)? errorBuilder;

  /// Callback when an error occurs
  final void Function(FlutterErrorDetails error)? onError;

  /// Whether to rethrow the error after handling
  final bool rethrowError;

  /// Fallback widget to show while recovering
  final Widget? fallback;

  const ErrorBoundary({
    super.key,
    required this.child,
    this.errorBuilder,
    this.onError,
    this.rethrowError = false,
    this.fallback,
  });

  @override
  State<ErrorBoundary> createState() => _ErrorBoundaryState();
}

class _ErrorBoundaryState extends State<ErrorBoundary> {
  FlutterErrorDetails? _error;

  @override
  void initState() {
    super.initState();
    // Register error handler for this subtree
    ErrorWidget.builder = (details) {
      _handleError(details);
      return _buildErrorWidget(details);
    };
  }

  void _handleError(FlutterErrorDetails details) {
    if (_error != null) return; // Already handling an error

    _error = details;

    // Call custom error handler
    widget.onError?.call(details);

    // Record in Crashlytics
    CrashlyticsService().recordFlutterError(details);

    // Log in debug mode
    if (kDebugMode) {
      debugPrint('ErrorBoundary caught error: ${details.exception}');
      debugPrint('Stack trace: ${details.stack}');
    }

    // Update UI
    if (mounted) {
      setState(() {});
    }

    // Rethrow if requested
    if (widget.rethrowError) {
      throw details.exception;
    }
  }

  Widget _buildErrorWidget(FlutterErrorDetails details) {
    // Use custom error builder if provided
    if (widget.errorBuilder != null) {
      return widget.errorBuilder!(details);
    }

    // Default error widget
    return Material(
      child: Container(
        padding: const EdgeInsets.all(16),
        alignment: Alignment.center,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              'Something went wrong',
              style: Theme.of(context).textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Please try again or contact support if the problem persists.',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            AppButton(
              text: 'Retry',
              onPressed: _retry,
              variant: AppButtonVariant.filled,
            ),
          ],
        ),
      ),
    );
  }

  void _retry() {
    setState(() {
      _error = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      return _buildErrorWidget(_error!);
    }

    // Wrap child in a builder to catch errors during build
    return Builder(
      builder: (context) {
        try {
          return widget.child;
        } catch (error, stackTrace) {
          final details = FlutterErrorDetails(
            exception: error,
            stack: stackTrace,
            library: 'ErrorBoundary',
            context: ErrorSummary('Error in ErrorBoundary child'),
          );
          _handleError(details);
          return _buildErrorWidget(details);
        }
      },
    );
  }
}

/// Provider-scoped error boundary for Riverpod integration
class ProviderErrorBoundary extends ConsumerStatefulWidget {
  final Widget child;
  final Widget Function(FlutterErrorDetails error)? errorBuilder;
  final void Function(FlutterErrorDetails error)? onError;

  const ProviderErrorBoundary({
    super.key,
    required this.child,
    this.errorBuilder,
    this.onError,
  });

  @override
  ConsumerState<ProviderErrorBoundary> createState() =>
      _ProviderErrorBoundaryState();
}

class _ProviderErrorBoundaryState extends ConsumerState<ProviderErrorBoundary> {
  FlutterErrorDetails? _error;

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      return widget.errorBuilder?.call(_error!) ??
          AppErrorPage(
            title: 'Something went wrong',
            message: 'An unexpected error occurred. Please try again.',
            onRetry: _retry,
          );
    }

    return ErrorBoundary(
      child: widget.child,
      onError: (details) {
        widget.onError?.call(details);
        setState(() => _error = details);
      },
      errorBuilder: (details) =>
          widget.errorBuilder?.call(details) ??
          AppErrorPage(
            title: 'Something went wrong',
            message: 'An unexpected error occurred. Please try again.',
            onRetry: _retry,
          ),
    );
  }

  void _retry() {
    setState(() => _error = null);
  }
}

/// Global error boundary for the entire app
class GlobalErrorBoundary extends StatelessWidget {
  final Widget child;

  const GlobalErrorBoundary({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return ErrorBoundary(
      child: child,
      onError: (details) {
        // Log critical errors
        CrashlyticsService().recordFlutterError(details);
      },
      errorBuilder: (details) => AppFatalError(
        title: 'Fatal Error',
        message: 'A critical error occurred. Please restart the app.',
        buttonText: 'Restart App',
        onPressed: () {
          // You could implement app restart logic here
          // For now, just show a message
        },
      ),
    );
  }
}

/// Utility class for handling errors in async operations
class AsyncErrorHandler {
  static Future<T> handle<T>(
    Future<T> Function() operation, {
    String? context,
    required void Function(Object error, StackTrace stackTrace) onError,
    T? fallbackValue,
  }) async {
    try {
      return await CrashlyticsService().runWithCrashlytics(
        operation,
        operation: context,
      );
    } catch (error, stackTrace) {
      onError(error, stackTrace);

      if (fallbackValue != null) {
        return fallbackValue;
      }

      rethrow;
    }
  }

  static Future<T?> safeCall<T>(
    Future<T> Function() operation, {
    String? context,
    T? defaultValue,
  }) async {
    try {
      return await CrashlyticsService().runWithCrashlytics(
        operation,
        operation: context,
      );
    } catch (error, stackTrace) {
      CrashlyticsService().recordError(
        error,
        stackTrace,
        reason: context,
        fatal: false,
      );
      return defaultValue;
    }
  }
}

/// Extension for easier async error handling
extension AsyncErrorExtension<T> on Future<T> {
  Future<T> handleError({
    String? context,
    required void Function(Object error, StackTrace stackTrace) onError,
    T? fallbackValue,
  }) {
    return AsyncErrorHandler.handle(
      () => this,
      context: context,
      onError: onError,
      fallbackValue: fallbackValue,
    );
  }

  Future<T?> safe({String? context, T? defaultValue}) {
    return AsyncErrorHandler.safeCall(
      () => this,
      context: context,
      defaultValue: defaultValue,
    );
  }
}
