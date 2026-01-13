import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/providers/storage_provider.dart';
import '../services/firebase_service.dart';

/// Provider for app pre-initialization (services that must be ready before UI)
final appPreInitProvider = FutureProvider<void>((ref) async {
  // Initialize ObjectBox store
  await ref.watch(objectBoxStoreInitializerProvider.future);

  // Any other pre-init services can go here
});

/// Provider for app post-initialization (services that can initialize after UI is ready)
final appPostInitProvider = FutureProvider<void>((ref) async {
  // Initialize Firebase services
  await FirebaseService().initialize(
    onMessageReceived: (message) {
      // Handle foreground messages
      debugPrint('Foreground message received: ${message.notification?.title}');
      // TODO: Show in-app notification or update UI
    },
    onMessageOpenedApp: (message) {
      // Handle message opened app
      debugPrint('Message opened app: ${message.notification?.title}');
      // TODO: Navigate to specific screen based on message data
    },
    onTokenRefresh: (token) {
      // Handle FCM token refresh
      debugPrint('FCM token refreshed: $token');
      // TODO: Send token to server for push notifications
    },
  );

  // Any other post-init services can go here
});
