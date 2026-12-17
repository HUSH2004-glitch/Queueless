import 'package:flutter/widgets.dart';

const _urduDigits = ['۰', '۱', '۲', '۳', '۴', '۵', '۶', '۷', '۸', '۹'];

/// Formats ASCII digits (`0–9`) into Urdu-Indic numerals (`۰–۹`) when
/// [locale] is Urdu and [useUrduNumerals] is enabled.
String formatLocaleDigits(
  String value, {
  required Locale locale,
  required bool useUrduNumerals,
}) {
  if (!useUrduNumerals || locale.languageCode != 'ur') {
    return value;
  }
  final buffer = StringBuffer();
  for (final rune in value.runes) {
    if (rune >= 0x30 && rune <= 0x39) {
      buffer.write(_urduDigits[rune - 0x30]);
    } else {
      buffer.writeCharCode(rune);
    }
  }
  return buffer.toString();
}
