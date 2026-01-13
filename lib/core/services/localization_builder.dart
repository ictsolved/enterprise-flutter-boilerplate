// Copyright (c) 2024, your company. All rights reserved. Use of this source code
// is governed by a BSD-style license that can be found in the LICENSE file.

import 'dart:async';
import 'dart:convert';

import 'package:build/build.dart';

/// Factory function for creating the localization builder
LocalizationBuilder localizationBuilder(BuilderOptions options) =>
    LocalizationBuilder();

/// Builder for generating localization constants from JSON files
class LocalizationBuilder implements Builder {
  @override
  FutureOr<void> build(BuildStep buildStep) async {
    // Only process the main English locale file for now
    final inputId = AssetId(
      buildStep.inputId.package,
      'assets/locales/en.json',
    );

    if (!await buildStep.canRead(inputId)) {
      return;
    }

    final content = await buildStep.readAsString(inputId);
    final translations = jsonDecode(content) as Map<String, dynamic>;
    final flattened = _flattenTranslations(translations);

    // Generate Dart constants
    final output = _generateConstants(flattened);

    // Write to generated file
    final outputId = AssetId(
      buildStep.inputId.package,
      'lib/core/services/localization.g.dart',
    );
    await buildStep.writeAsString(outputId, output);
  }

  @override
  Map<String, List<String>> get buildExtensions => {
    'assets/locales/en.json': ['lib/core/services/localization.g.dart'],
  };

  /// Flatten nested translation map to dot notation
  Map<String, dynamic> _flattenTranslations(
    Map<String, dynamic> translations, [
    String prefix = '',
  ]) {
    final result = <String, dynamic>{};

    for (final entry in translations.entries) {
      final key = prefix.isEmpty ? entry.key : '$prefix.${entry.key}';

      if (entry.value is Map<String, dynamic>) {
        result.addAll(
          _flattenTranslations(entry.value as Map<String, dynamic>, key),
        );
      } else {
        result[key] = entry.value.toString();
      }
    }

    return result;
  }

  /// Generate Dart constants from flattened translations
  String _generateConstants(Map<String, dynamic> translations) {
    final buffer = StringBuffer();

    buffer.writeln('// Generated localization constants');
    buffer.writeln(
      '// Do not modify this file directly. It is generated from JSON locale files.',
    );
    buffer.writeln('//');
    buffer.writeln('// To regenerate: flutter pub run build_runner build');
    buffer.writeln('');
    buffer.writeln("import 'package:flutter/material.dart';");
    buffer.writeln("import 'localization_service.dart';");
    buffer.writeln('');
    buffer.writeln('class AppLocalizations {');

    // Generate constants
    for (final entry in translations.entries) {
      final constName = _toConstName(entry.key);
      buffer.writeln("  static const String $constName = '${entry.key}';");
    }

    buffer.writeln('}');
    buffer.writeln('');
    buffer.writeln('/// Type-safe localization extension');
    buffer.writeln('extension LocalizationExtension on BuildContext {');
    buffer.writeln('  /// Get localized string with compile-time safety');
    buffer.writeln('  String tr(String key, [Map<String, String>? args]) {');
    buffer.writeln('    return _tr(key, args);');
    buffer.writeln('  }');
    buffer.writeln('');
    buffer.writeln('  /// Get pluralized string with compile-time safety');
    buffer.writeln(
      '  String plural(String key, int count, [Map<String, String>? args]) {',
    );
    buffer.writeln('    return _plural(key, count, args);');
    buffer.writeln('  }');
    buffer.writeln('');
    buffer.writeln('  // Common translations with autocomplete');

    // Generate extension getters for common translations
    final commonKeys = translations.keys
        .where((key) => key.startsWith('common.'))
        .toList();
    for (final key in commonKeys) {
      final getterName = _toGetterName(key.replaceFirst('common.', ''));
      buffer.writeln(
        '  String get $getterName => tr(AppLocalizations.${_toConstName(key)});',
      );
    }

    // Navigation
    final navKeys = translations.keys
        .where((key) => key.startsWith('nav.'))
        .toList();
    if (navKeys.isNotEmpty) {
      buffer.writeln('');
      buffer.writeln('  // Navigation');
      for (final key in navKeys) {
        final getterName = _toGetterName(key.replaceFirst('nav.', ''));
        buffer.writeln(
          '  String get $getterName => tr(AppLocalizations.${_toConstName(key)});',
        );
      }
    }

    // Authentication
    final authKeys = translations.keys
        .where((key) => key.startsWith('auth.'))
        .toList();
    if (authKeys.isNotEmpty) {
      buffer.writeln('');
      buffer.writeln('  // Authentication');
      for (final key in authKeys) {
        final getterName = _toGetterName(key.replaceFirst('auth.', ''));
        buffer.writeln(
          '  String get $getterName => tr(AppLocalizations.${_toConstName(key)});',
        );
      }
    }

    // Validation
    final validationKeys = translations.keys
        .where((key) => key.startsWith('validation.'))
        .toList();
    if (validationKeys.isNotEmpty) {
      buffer.writeln('');
      buffer.writeln('  // Validation');
      for (final key in validationKeys) {
        final getterName = _toGetterName(key.replaceFirst('validation.', ''));
        buffer.writeln(
          '  String get $getterName => tr(AppLocalizations.${_toConstName(key)});',
        );
      }
    }

    // Errors
    final errorKeys = translations.keys
        .where((key) => key.startsWith('error.'))
        .toList();
    if (errorKeys.isNotEmpty) {
      buffer.writeln('');
      buffer.writeln('  // Errors');
      for (final key in errorKeys) {
        final getterName = _toGetterName(key.replaceFirst('error.', ''));
        buffer.writeln(
          '  String get $getterName => tr(AppLocalizations.${_toConstName(key)});',
        );
      }
    }

    // Messages
    final messageKeys = translations.keys
        .where((key) => key.startsWith('message.'))
        .toList();
    if (messageKeys.isNotEmpty) {
      buffer.writeln('');
      buffer.writeln('  // Messages');
      for (final key in messageKeys) {
        final translation = translations[key] as String;
        final params = _extractParameters(translation);

        if (params.isNotEmpty) {
          // Generate method with parameters
          final methodName = _toGetterName(key.replaceFirst('message.', ''));
          final paramList = params
              .map((param) => 'required String $param')
              .join(', ');
          buffer.writeln('  String $methodName({$paramList}) =>');
          final paramMap = params
              .map((param) => '\'$param\': $param')
              .join(', ');
          buffer.writeln(
            '      tr(AppLocalizations.${_toConstName(key)}, {$paramMap});',
          );
        } else {
          // Generate simple getter
          final getterName = _toGetterName(key.replaceFirst('message.', ''));
          buffer.writeln(
            '  String get $getterName => tr(AppLocalizations.${_toConstName(key)});',
          );
        }
      }
    }

    // Feature-specific (posts example)
    final featureKeys = translations.keys
        .where((key) => key.startsWith('features.'))
        .toList();
    if (featureKeys.isNotEmpty) {
      buffer.writeln('');
      buffer.writeln('  // Feature-specific');
      for (final key in featureKeys) {
        final parts = key.split('.');
        if (parts.length >= 3) {
          final featureName = parts[1];
          final keyName = parts.sublist(2).join('_');
          final getterName =
              '$featureName${_toGetterName(keyName, capitalize: true)}';
          buffer.writeln(
            '  String get $getterName => tr(AppLocalizations.${_toConstName(key)});',
          );
        }
      }
    }

    buffer.writeln('}');
    buffer.writeln('');
    buffer.writeln('/// Global helper functions for localization');
    buffer.writeln('String _tr(String key, [Map<String, String>? args]) {');
    buffer.writeln('  return LocalizationService().translate(key, args);');
    buffer.writeln('}');
    buffer.writeln('');
    buffer.writeln(
      'String _plural(String key, int count, [Map<String, String>? args]) {',
    );
    buffer.writeln('  return LocalizationService().plural(key, count, args);');
    buffer.writeln('}');

    return buffer.toString();
  }

  /// Convert translation key to Dart constant name (lowerCamelCase)
  String _toConstName(String key) {
    final parts = key.split('.').expand((part) => part.split('_')).toList();
    if (parts.isEmpty) return key;

    // First part lowercase, subsequent parts capitalized
    final result = parts
        .asMap()
        .map((index, part) {
          if (index == 0) {
            return MapEntry(index, part.toLowerCase());
          } else {
            return MapEntry(
              index,
              part[0].toUpperCase() + part.substring(1).toLowerCase(),
            );
          }
        })
        .values
        .join('');

    return result.replaceAll('-', '_');
  }

  /// Extract parameters from translation string (e.g., {{variable}})
  List<String> _extractParameters(String translation) {
    final paramRegex = RegExp(r'\{\{(\w+)\}\}');
    final matches = paramRegex.allMatches(translation);
    return matches.map((match) => match.group(1)!).toSet().toList();
  }

  /// Convert key part to getter name (camelCase)
  String _toGetterName(String key, {bool capitalize = false}) {
    final parts = key.split('_');
    final result = parts
        .map((part) {
          if (part.isEmpty) return '';
          return part[0].toUpperCase() + part.substring(1).toLowerCase();
        })
        .join('');

    return capitalize
        ? result
        : (result[0].toLowerCase() + result.substring(1));
  }
}
