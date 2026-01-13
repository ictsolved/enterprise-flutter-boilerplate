import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Localization service for multi-language support
class LocalizationService {
  static final LocalizationService _instance = LocalizationService._internal();
  factory LocalizationService() => _instance;
  LocalizationService._internal();

  static const String supportedLocales = 'en';
  static const String fallbackLocale = 'en';

  Map<String, String> _localizedStrings = {};
  Locale _currentLocale = const Locale('en');

  /// Initialize localization service
  Future<void> initialize([String locale = 'en']) async {
    _currentLocale = Locale(locale);
    await loadLocale(locale);
  }

  /// Load locale strings from assets
  Future<void> loadLocale(String locale) async {
    try {
      final jsonString = await rootBundle.loadString(
        'assets/locales/$locale.json',
      );
      final Map<String, dynamic> jsonMap = json.decode(jsonString);
      _localizedStrings = jsonMap.map(
        (key, value) => MapEntry(key, value.toString()),
      );
    } catch (e) {
      debugPrint('Failed to load locale $locale: $e');
      // Load fallback locale
      if (locale != fallbackLocale) {
        await loadLocale(fallbackLocale);
      }
    }
  }

  /// Get localized string
  String translate(String key, [Map<String, String>? args]) {
    String translation = _localizedStrings[key] ?? key;

    if (args != null) {
      args.forEach((argKey, value) {
        translation = translation.replaceAll('{{$argKey}}', value);
      });
    }

    return translation;
  }

  /// Get pluralized string
  String plural(String key, int count, [Map<String, String>? args]) {
    final pluralKey = count == 1 ? '${key}_one' : '${key}_other';
    final translation =
        _localizedStrings[pluralKey] ?? _localizedStrings[key] ?? key;

    final allArgs = {'count': count.toString(), ...?args};
    return translate(translation, allArgs);
  }

  /// Check if key exists
  bool hasKey(String key) {
    return _localizedStrings.containsKey(key);
  }

  /// Get current locale
  Locale get currentLocale => _currentLocale;

  /// Get all localized strings (for debugging)
  Map<String, String> get allStrings => Map.from(_localizedStrings);

  /// Change locale
  Future<void> changeLocale(String locale) async {
    await initialize(locale);
  }
}

/// Global function for translation (when context is not available)
String tr(String key, [Map<String, String>? args]) {
  return LocalizationService().translate(key, args);
}

/// Note: TranslationKeys class removed - use AppLocalizations from localization.g.dart instead
/// This provides type-safe constants with proper lowerCamelCase naming

/// Localization delegate for Flutter's localization system
class AppLocalizationsDelegate
    extends LocalizationsDelegate<LocalizationService> {
  const AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      supportedLocales.contains(locale.languageCode);

  @override
  Future<LocalizationService> load(Locale locale) async {
    await LocalizationService().initialize(locale.languageCode);
    return LocalizationService();
  }

  @override
  bool shouldReload(AppLocalizationsDelegate old) => false;

  static const List<String> supportedLocales = ['en'];
}
