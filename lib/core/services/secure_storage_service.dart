import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Secure storage service for sensitive data
class SecureStorageService {
  static final SecureStorageService _instance =
      SecureStorageService._internal();
  factory SecureStorageService() => _instance;
  SecureStorageService._internal();

  final FlutterSecureStorage _storage = const FlutterSecureStorage(
    iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
  );

  // Storage keys
  static const String _authTokenKey = 'auth_token';
  static const String _refreshTokenKey = 'refresh_token';
  static const String _userIdKey = 'user_id';
  static const String _userProfileKey = 'user_profile';
  static const String _deviceIdKey = 'device_id';
  static const String _biometricEnabledKey = 'biometric_enabled';
  static const String _appSettingsKey = 'app_settings';
  static const String _fcmTokenKey = 'fcm_token';

  /// Authentication tokens
  Future<void> saveAuthToken(String token) async {
    await _storage.write(key: _authTokenKey, value: token);
  }

  Future<String?> getAuthToken() async {
    return _storage.read(key: _authTokenKey);
  }

  Future<void> saveRefreshToken(String token) async {
    await _storage.write(key: _refreshTokenKey, value: token);
  }

  Future<String?> getRefreshToken() async {
    return _storage.read(key: _refreshTokenKey);
  }

  Future<void> clearAuthTokens() async {
    await _storage.delete(key: _authTokenKey);
    await _storage.delete(key: _refreshTokenKey);
  }

  /// User data
  Future<void> saveUserId(String userId) async {
    await _storage.write(key: _userIdKey, value: userId);
  }

  Future<String?> getUserId() async {
    return _storage.read(key: _userIdKey);
  }

  Future<void> saveUserProfile(Map<String, dynamic> profile) async {
    final profileJson = jsonEncode(profile);
    await _storage.write(key: _userProfileKey, value: profileJson);
  }

  Future<Map<String, dynamic>?> getUserProfile() async {
    final profileJson = await _storage.read(key: _userProfileKey);
    if (profileJson != null) {
      try {
        return jsonDecode(profileJson) as Map<String, dynamic>;
      } catch (e) {
        // Invalid JSON, remove corrupted data
        await _storage.delete(key: _userProfileKey);
        return null;
      }
    }
    return null;
  }

  /// Device information
  Future<void> saveDeviceId(String deviceId) async {
    await _storage.write(key: _deviceIdKey, value: deviceId);
  }

  Future<String?> getDeviceId() async {
    return _storage.read(key: _deviceIdKey);
  }

  /// Biometric authentication
  Future<void> setBiometricEnabled(bool enabled) async {
    await _storage.write(key: _biometricEnabledKey, value: enabled.toString());
  }

  Future<bool> isBiometricEnabled() async {
    final value = await _storage.read(key: _biometricEnabledKey);
    return value == 'true';
  }

  /// App settings
  Future<void> saveAppSettings(Map<String, dynamic> settings) async {
    final settingsJson = jsonEncode(settings);
    await _storage.write(key: _appSettingsKey, value: settingsJson);
  }

  Future<Map<String, dynamic>?> getAppSettings() async {
    final settingsJson = await _storage.read(key: _appSettingsKey);
    if (settingsJson != null) {
      try {
        return jsonDecode(settingsJson) as Map<String, dynamic>;
      } catch (e) {
        // Invalid JSON, remove corrupted data
        await _storage.delete(key: _appSettingsKey);
        return null;
      }
    }
    return null;
  }

  /// FCM token
  Future<void> saveFCMToken(String token) async {
    await _storage.write(key: _fcmTokenKey, value: token);
  }

  Future<String?> getFCMToken() async {
    return _storage.read(key: _fcmTokenKey);
  }

  /// Generic key-value operations
  Future<void> saveValue(String key, String value) async {
    await _storage.write(key: key, value: value);
  }

  Future<String?> getValue(String key) async {
    return _storage.read(key: key);
  }

  Future<void> removeValue(String key) async {
    await _storage.delete(key: key);
  }

  /// Clear all stored data
  Future<void> clearAll() async {
    await _storage.deleteAll();
  }

  /// Check if secure storage is available
  Future<bool> isAvailable() async {
    try {
      await _storage.read(key: 'test_key');
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Get all stored keys (for debugging)
  Future<Map<String, String>> getAllValues() async {
    return _storage.readAll();
  }
}

/// Extension for easy access to secure storage
extension SecureStorageExtension on SecureStorageService {
  /// Save authentication data
  Future<void> saveAuthData({
    required String userId,
    String? authToken,
    String? refreshToken,
    Map<String, dynamic>? userProfile,
  }) async {
    await Future.wait([
      saveUserId(userId),
      if (authToken != null) saveAuthToken(authToken),
      if (refreshToken != null) saveRefreshToken(refreshToken),
      if (userProfile != null) saveUserProfile(userProfile),
    ]);
  }

  /// Clear all authentication data
  Future<void> clearAuthData() async {
    await Future.wait([
      clearAuthTokens(),
      removeValue('user_id'),
      removeValue('user_profile'),
      removeValue('fcm_token'),
    ]);
  }

  /// Check if user is authenticated
  Future<bool> isAuthenticated() async {
    final token = await getAuthToken();
    final userId = await getUserId();
    return token != null && userId != null;
  }
}
