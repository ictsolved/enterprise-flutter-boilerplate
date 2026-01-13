import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'app.dart';
import 'core/navigation/app_router.dart';
import 'core/services/crashlytics_service.dart';
import 'core/storage/objectbox_store.dart';
import 'shared/providers/storage_provider.dart';

void main() {
  // Run the entire app in a zone to catch all uncaught errors
  runZonedGuarded<Future<void>>(
    () async {
      WidgetsFlutterBinding.ensureInitialized();

      // Initialize Firebase first (needed for Crashlytics)
      // TODO: Initialize Firebase - Configure your Firebase project and update firebase_options.dart
      await Firebase.initializeApp();

      // Initialize Crashlytics as early as possible
      await CrashlyticsService().initialize();

      // Initialize ObjectBox
      final objectBoxStore = await ObjectBoxStore.create();

      runApp(
        ProviderScope(
          overrides: [objectBoxStoreProvider.overrideWithValue(objectBoxStore)],
          child: const MainApp(),
        ),
      );
    },
    (error, stackTrace) {
      // This catches any uncaught errors in the zone
      _handleUncaughtError(error, stackTrace);
    },
    zoneSpecification: ZoneSpecification(
      // Intercept print statements in production
      print: (self, parent, zone, line) {
        // In production, you might want to log to a service instead
        if (kDebugMode) {
          parent.print(zone, line);
        } else {
          // Could send to logging service
          developer.log(line, name: 'FlutterApp');
        }
      },
    ),
  );
}

/// Handle uncaught errors that escape all try-catch blocks
void _handleUncaughtError(Object error, StackTrace stackTrace) {
  // Log to console in debug mode
  if (kDebugMode) {
    developer.log(
      'Uncaught error',
      error: error,
      stackTrace: stackTrace,
      name: 'FlutterError',
    );
  }

  // Record in Crashlytics (this is redundant with the service's handlers but ensures coverage)
  CrashlyticsService().recordError(
    error,
    stackTrace,
    reason: 'Uncaught error in zone',
    fatal: true, // Mark as fatal since it wasn't caught
  );

  // In production, you might want to show a custom error screen
  // or restart the app, but for now we let Flutter handle it
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return App(router: appRouter);
  }
}
