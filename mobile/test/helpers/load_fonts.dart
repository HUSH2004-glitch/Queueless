import 'dart:io';

import 'package:flutter/services.dart';

bool _fontsLoaded = false;

/// Loads bundled Inter, JetBrainsMono, and NotoNaskhArabic font files into
/// Flutter's test font registry for deterministic golden rendering.
Future<void> loadBundledTestFonts() async {
  if (_fontsLoaded) return;

  Future<void> loadFamily(String family, List<String> paths) async {
    final loader = FontLoader(family);
    for (final relativePath in paths) {
      final file = File(relativePath);
      final bytes = await file.readAsBytes();
      loader.addFont(Future.value(ByteData.sublistView(bytes)));
    }
    await loader.load();
  }

  await loadFamily('Inter', const [
    'assets/fonts/Inter-Regular.ttf',
    'assets/fonts/Inter-Medium.ttf',
    'assets/fonts/Inter-SemiBold.ttf',
    'assets/fonts/Inter-Bold.ttf',
  ]);
  await loadFamily('JetBrainsMono', const [
    'assets/fonts/JetBrainsMono-Regular.ttf',
    'assets/fonts/JetBrainsMono-Medium.ttf',
    'assets/fonts/JetBrainsMono-Bold.ttf',
  ]);
  await loadFamily('NotoNaskhArabic', const [
    'assets/fonts/NotoNaskhArabic-Regular.ttf',
  ]);

  _fontsLoaded = true;
}
