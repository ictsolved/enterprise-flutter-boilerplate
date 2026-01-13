import 'dart:async';

import 'package:build/build.dart';
import 'package:glob/glob.dart';

/// Factory function for creating the asset generator
AssetGenerator assetGenerator(BuilderOptions options) => AssetGenerator();

/// Builder for generating asset constants from assets directory
class AssetGenerator implements Builder {
  @override
  FutureOr<void> build(BuildStep buildStep) async {
    // Find all asset files (excluding locales)
    final allAssets = Glob('assets/**/*.*');

    final assetMap = <String, String>{};

    // Collect all asset paths (excluding locales)
    await for (final input in buildStep.findAssets(allAssets)) {
      final assetPath = input.path;
      // Skip locale files
      if (!assetPath.startsWith('assets/locales/')) {
        final constName = _toConstName(assetPath);
        assetMap[constName] = assetPath;
      }
    }

    // Generate Dart constants
    final output = _generateAssetConstants(assetMap);

    // Write to generated file
    final outputFile = AssetId(
      buildStep.inputId.package,
      'lib/core/common/assets.g.dart',
    );
    await buildStep.writeAsString(outputFile, output);
  }

  @override
  Map<String, List<String>> get buildExtensions => {
    'assets/locales/en.json': ['lib/core/common/assets.g.dart'],
  };

  /// Generate Dart constants from asset map
  String _generateAssetConstants(Map<String, String> assets) {
    final buffer = StringBuffer();

    buffer.writeln('// Generated asset constants');
    buffer.writeln(
      '// Do not modify this file directly. It is generated from assets directory.',
    );
    buffer.writeln('//');
    buffer.writeln('// To regenerate: flutter pub run build_runner build');
    buffer.writeln('');
    buffer.writeln("class AppAssets {");

    // Simple asset constants
    for (final entry in assets.entries) {
      buffer.writeln("  static const String ${entry.key} = '${entry.value}';");
    }

    buffer.writeln('}');
    buffer.writeln('');
    buffer.writeln('/// Extension for easy asset access');
    buffer.writeln('extension AssetExtension on String {');
    buffer.writeln('  /// Get asset path - useful for debugging');
    buffer.writeln('  String get assetPath => this;');
    buffer.writeln('}');

    return buffer.toString();
  }

  /// Convert asset path to Dart constant name (lowerCamelCase)
  String _toConstName(String assetPath) {
    // Remove 'assets/' prefix and file extension
    final withoutAssets = assetPath.replaceFirst('assets/', '');
    final withoutExtension = withoutAssets.replaceAll(RegExp(r'\.[^.]+$'), '');

    // Split by path separators and underscores
    final parts = withoutExtension
        .split('/')
        .expand((part) => part.split('_'))
        .toList();
    if (parts.isEmpty) return assetPath;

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
}
