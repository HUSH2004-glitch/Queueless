import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _arb(String name) => jsonDecode(
      File('lib/core/l10n/$name').readAsStringSync(),
    ) as Map<String, dynamic>;

Set<String> _placeholders(Map<String, dynamic> metadata) =>
    (metadata['placeholders'] as Map<String, dynamic>? ?? {}).keys.toSet();

void main() {
  test('English and Urdu ARBs have identical keys and placeholders', () {
    final en = _arb('app_en.arb');
    final ur = _arb('app_ur.arb');
    expect(en.keys.toSet(), ur.keys.toSet());
    for (final key in en.keys.where((key) => !key.startsWith('@'))) {
      final enMeta = en['@$key'];
      final urMeta = ur['@$key'];
      if (enMeta is Map<String, dynamic> && urMeta is Map<String, dynamic>) {
        expect(_placeholders(enMeta), _placeholders(urMeta), reason: key);
      }
    }
  });
}
