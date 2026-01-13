/// Application configuration management
class AppConfig {
  static const String appName = 'Enterprise Boilerplate';
  static const String appVersion = '1.0.0';
  static const int appVersionCode = 1;

  // API Configuration
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://jsonplaceholder.typicode.com',
  );

  static const Duration apiTimeout = Duration(seconds: 30);
  static const int maxRetryAttempts = 3;

  // Feature Flags
  static const bool enableAnalytics = bool.fromEnvironment(
    'ENABLE_ANALYTICS',
    defaultValue: true,
  );

  static const bool enableCrashReporting = bool.fromEnvironment(
    'ENABLE_CRASH_REPORTING',
    defaultValue: true,
  );

  static const bool enableOfflineMode = bool.fromEnvironment(
    'ENABLE_OFFLINE_MODE',
    defaultValue: true,
  );

  static const bool enablePushNotifications = bool.fromEnvironment(
    'ENABLE_PUSH_NOTIFICATIONS',
    defaultValue: true,
  );

  // Storage Configuration
  static const String databaseName = 'enterprise_boilerplate.db';
  static const int databaseVersion = 1;

  // Cache Configuration
  static const Duration cacheMaxAge = Duration(hours: 24);
  static const int maxCacheSize = 100 * 1024 * 1024; // 100MB

  // UI Configuration
  static const double defaultBorderRadius = 8.0;
  static const Duration defaultAnimationDuration = Duration(milliseconds: 300);

  // Network Configuration
  static const int maxConcurrentRequests = 10;
  static const Duration connectivityCheckInterval = Duration(seconds: 30);

  // Firebase Configuration
  static const String firebaseProjectId = String.fromEnvironment(
    'FIREBASE_PROJECT_ID',
    defaultValue: '',
  );

  // Security Configuration
  static const bool requireBiometricAuth = bool.fromEnvironment(
    'REQUIRE_BIOMETRIC_AUTH',
    defaultValue: false,
  );

  static const Duration sessionTimeout = Duration(hours: 24);

  // Development Configuration
  static const bool enableDevTools = bool.fromEnvironment(
    'ENABLE_DEV_TOOLS',
    defaultValue: false,
  );

  static const bool enableMockData = bool.fromEnvironment(
    'ENABLE_MOCK_DATA',
    defaultValue: false,
  );
}

/// Environment types
enum Environment { development, staging, production }

/// Current environment (can be set at build time)
Environment get currentEnvironment {
  const envName = String.fromEnvironment(
    'ENVIRONMENT',
    defaultValue: 'development',
  );
  return Environment.values.firstWhere(
    (env) => env.name == envName,
    orElse: () => Environment.development,
  );
}

/// Environment-specific configuration
extension EnvironmentConfig on Environment {
  bool get isDevelopment => this == Environment.development;
  bool get isStaging => this == Environment.staging;
  bool get isProduction => this == Environment.production;

  String get apiBaseUrl => AppConfig.apiBaseUrl;

  bool get enableLogging => !isProduction;
  bool get enableDevTools => isDevelopment;
  bool get enableMockData => isDevelopment;
  bool get enableAnalytics => !isDevelopment || AppConfig.enableAnalytics;
  bool get enableCrashReporting => AppConfig.enableCrashReporting;
}
