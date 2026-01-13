import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Provider for network connectivity status
final connectivityProvider =
    NotifierProvider<ConnectivityNotifier, List<ConnectivityResult>>(
      ConnectivityNotifier.new,
    );

/// Provider for connection status (online/offline)
final isOnlineProvider = Provider<bool>((ref) {
  final connectivity = ref.watch(connectivityProvider);
  return !connectivity.contains(ConnectivityResult.none) &&
      connectivity.isNotEmpty;
});

class ConnectivityNotifier extends Notifier<List<ConnectivityResult>> {
  final Connectivity _connectivity = Connectivity();
  StreamSubscription<List<ConnectivityResult>>? _subscription;

  @override
  List<ConnectivityResult> build() {
    _initConnectivity();
    _subscription = _connectivity.onConnectivityChanged.listen((result) {
      state = result;
    });

    // Cleanup when the provider is disposed
    ref.onDispose(() {
      _subscription?.cancel();
    });

    return [ConnectivityResult.none];
  }

  Future<void> _initConnectivity() async {
    try {
      final result = await _connectivity.checkConnectivity();
      state = result;
    } catch (e) {
      state = [ConnectivityResult.none];
    }
  }

  Future<void> checkConnectivity() async {
    try {
      final result = await _connectivity.checkConnectivity();
      state = result;
    } catch (e) {
      state = [ConnectivityResult.none];
    }
  }
}
