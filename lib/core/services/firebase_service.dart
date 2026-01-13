import 'dart:async';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

import 'crashlytics_service.dart';
import 'fcm_service.dart';

/// Firebase Service Manager - handles all Firebase services initialization
class FirebaseService {
  static final FirebaseService _instance = FirebaseService._internal();
  factory FirebaseService() => _instance;
  FirebaseService._internal();

  final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;

  bool _isInitialized = false;
  String? _fcmToken;

  /// Initialize all Firebase services
  Future<void> initialize({
    required Function(RemoteMessage) onMessageReceived,
    required Function(RemoteMessage) onMessageOpenedApp,
    required Function(String?) onTokenRefresh,
  }) async {
    if (_isInitialized) return;

    try {
      // Initialize Firebase Core
      await Firebase.initializeApp();
      debugPrint('Firebase Core initialized');

      // Initialize Crashlytics first (should be done early)
      await CrashlyticsService().initialize();
      debugPrint('Firebase Crashlytics initialized');

      // Initialize FCM
      await FCMService().initialize(
        onMessageReceived: onMessageReceived,
        onMessageOpenedApp: onMessageOpenedApp,
        onTokenRefresh: (token) {
          _fcmToken = token;
          onTokenRefresh(token);
        },
      );
      debugPrint('Firebase FCM initialized');

      // Set up analytics
      await _setupAnalytics();

      _isInitialized = true;
      debugPrint('All Firebase services initialized successfully');
    } catch (e) {
      debugPrint('Failed to initialize Firebase services: $e');
      await CrashlyticsService().recordError(e, StackTrace.current);
      rethrow;
    }
  }

  /// Set up Firebase Analytics
  Future<void> _setupAnalytics() async {
    try {
      // Enable analytics collection
      await _analytics.setAnalyticsCollectionEnabled(true);

      // Set default event parameters if needed
      await _analytics.setDefaultEventParameters({
        'app_version': '1.0.0',
        'platform': 'mobile',
      });

      debugPrint('Firebase Analytics configured');
    } catch (e) {
      debugPrint('Failed to setup analytics: $e');
    }
  }

  /// Log an event to Analytics
  Future<void> logEvent({
    required String name,
    Map<String, Object>? parameters,
  }) async {
    try {
      await _analytics.logEvent(name: name, parameters: parameters);
    } catch (e) {
      debugPrint('Failed to log analytics event: $e');
    }
  }

  /// Log screen view
  Future<void> logScreenView({
    required String screenName,
    String? screenClass,
  }) async {
    try {
      await _analytics.logScreenView(
        screenName: screenName,
        screenClass: screenClass,
      );
    } catch (e) {
      debugPrint('Failed to log screen view: $e');
    }
  }

  /// Set user properties
  Future<void> setUserProperty({
    required String name,
    required String value,
  }) async {
    try {
      await _analytics.setUserProperty(name: name, value: value);
    } catch (e) {
      debugPrint('Failed to set user property: $e');
    }
  }

  /// Set user ID
  Future<void> setUserId(String? userId) async {
    try {
      await _analytics.setUserId(id: userId);
    } catch (e) {
      debugPrint('Failed to set user ID: $e');
    }
  }

  /// Log app open
  Future<void> logAppOpen() async {
    try {
      await _analytics.logAppOpen();
    } catch (e) {
      debugPrint('Failed to log app open: $e');
    }
  }

  /// Log custom event for feature usage
  Future<void> logFeatureUsage(
    String featureName, [
    Map<String, Object>? parameters,
  ]) async {
    await logEvent(
      name: 'feature_usage',
      parameters: {'feature': featureName, ...?parameters},
    );
  }

  /// Log error event
  Future<void> logError(
    String errorMessage, [
    Map<String, Object>? parameters,
  ]) async {
    await logEvent(
      name: 'error_occurred',
      parameters: {'error_message': errorMessage, ...?parameters},
    );
  }

  /// Subscribe to FCM topic
  Future<void> subscribeToTopic(String topic) async {
    await FCMService().subscribeToTopic(topic);
  }

  /// Unsubscribe from FCM topic
  Future<void> unsubscribeFromTopic(String topic) async {
    await FCMService().unsubscribeFromTopic(topic);
  }

  /// Get FCM token
  String? get fcmToken => FCMService().fcmToken ?? _fcmToken;

  /// Check if Firebase is initialized
  bool get isInitialized => _isInitialized;

  /// Get analytics instance for advanced usage
  FirebaseAnalytics get analytics => _analytics;

  /// Get FCM service instance
  FCMService get fcm => FCMService();

  /// Get Crashlytics service instance
  CrashlyticsService get crashlytics => CrashlyticsService();
}

/// Analytics helper class for common events
class AnalyticsEvents {
  static const String screenView = 'screen_view';
  static const String buttonClick = 'button_click';
  static const String featureUsage = 'feature_usage';
  static const String errorOccurred = 'error_occurred';
  static const String appOpen = 'app_open';
  static const String login = 'login';
  static const String logout = 'logout';
  static const String signUp = 'sign_up';
  static const String purchase = 'purchase';
}

/// Extension for easy analytics logging
extension AnalyticsExtension on BuildContext {
  /// Log screen view for current route
  void logScreenView([String? screenName]) {
    final name = screenName ?? ModalRoute.of(this)?.settings.name ?? 'unknown';
    FirebaseService().logScreenView(screenName: name);
  }

  /// Log button click event
  void logButtonClick(String buttonName, [Map<String, Object>? parameters]) {
    FirebaseService().logEvent(
      name: AnalyticsEvents.buttonClick,
      parameters: {'button_name': buttonName, ...?parameters},
    );
  }

  /// Log feature usage
  void logFeatureUsage(String featureName, [Map<String, Object>? parameters]) {
    FirebaseService().logFeatureUsage(featureName, parameters);
  }
}
