import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Guards the layering rule from the brief:
/// presentation never imports data, and domain imports neither data,
/// presentation nor Flutter.
void main() {
  final featuresDir = Directory('lib/features');

  Iterable<(String, String)> importsIn(String layer) sync* {
    for (final feature in featuresDir.listSync().whereType<Directory>()) {
      final dir = Directory('${feature.path}/$layer');
      if (!dir.existsSync()) continue;
      for (final file in dir.listSync(recursive: true).whereType<File>()) {
        if (!file.path.endsWith('.dart')) continue;
        for (final line in file.readAsLinesSync()) {
          final trimmed = line.trim();
          if (trimmed.startsWith('import ') || trimmed.startsWith('export ')) {
            yield (file.path, trimmed);
          }
        }
      }
    }
  }

  test('presentation layer never imports the data layer', () {
    final offenders = importsIn('presentation')
        .where((e) => e.$2.contains('/data/'))
        .toList();
    expect(offenders, isEmpty, reason: offenders.join('\n'));
  });

  test('domain layer depends on nothing outside itself', () {
    final offenders = importsIn('domain')
        .where(
          (e) =>
              e.$2.contains('/data/') ||
              e.$2.contains('/presentation/') ||
              e.$2.contains('package:flutter/'),
        )
        .toList();
    expect(offenders, isEmpty, reason: offenders.join('\n'));
  });
}
