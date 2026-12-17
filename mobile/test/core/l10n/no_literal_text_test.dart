import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('feature Text widgets do not contain user-facing string literals', () {
    final root = Directory('lib/features');
    final violations = <String>[];
    for (final file
        in root
            .listSync(recursive: true)
            .whereType<File>()
            .where((file) => file.path.endsWith('.dart'))) {
      final lines = file.readAsLinesSync();
      for (var index = 0; index < lines.length; index++) {
        if (RegExp("Text\\(\\s*(const\\s+)?['\\\"][A-Za-z]")
            .hasMatch(lines[index])) {
          violations.add('${file.path}:${index + 1}');
        }
      }
    }
    expect(violations, isEmpty, reason: violations.join('\n'));
  });
}
