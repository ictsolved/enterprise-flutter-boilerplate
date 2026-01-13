import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Provider for global loading state
final globalLoaderProvider = NotifierProvider<GlobalLoaderNotifier, bool>(
  GlobalLoaderNotifier.new,
);

/// Provider for loading state with message
final loadingMessageProvider =
    NotifierProvider<LoadingMessageNotifier, String?>(
      LoadingMessageNotifier.new,
    );

class GlobalLoaderNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  void show() {
    state = true;
  }

  void hide() {
    state = false;
  }

  void toggle() {
    state = !state;
  }
}

class LoadingMessageNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void setMessage(String message) {
    state = message;
  }

  void clearMessage() {
    state = null;
  }
}

/// Utility class for managing global loading with network requests
class GlobalLoader {
  final GlobalLoaderNotifier _loader;
  final LoadingMessageNotifier _message;

  GlobalLoader(this._loader, this._message);

  /// Show loading with optional message
  void show([String? message]) {
    _loader.show();
    if (message != null) {
      _message.setMessage(message);
    }
  }

  /// Hide loading and clear message
  void hide() {
    _loader.hide();
    _message.clearMessage();
  }

  /// Execute async operation with loading
  Future<T> execute<T>(
    Future<T> Function() operation, {
    String? message,
  }) async {
    show(message);
    try {
      final result = await operation();
      return result;
    } finally {
      hide();
    }
  }

  /// Execute async operation with loading and error handling
  Future<T?> executeSafe<T>(
    Future<T> Function() operation, {
    String? message,
    Function(Object error)? onError,
  }) async {
    show(message);
    try {
      final result = await operation();
      return result;
    } catch (e) {
      onError?.call(e);
      return null;
    } finally {
      hide();
    }
  }
}

/// Provider for GlobalLoader instance
final globalLoaderInstanceProvider = Provider<GlobalLoader>((ref) {
  final loader = ref.watch(globalLoaderProvider.notifier);
  final message = ref.watch(loadingMessageProvider.notifier);
  return GlobalLoader(loader, message);
});
