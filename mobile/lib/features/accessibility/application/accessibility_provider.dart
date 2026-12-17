import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';

abstract interface class TurnAnnouncementService {
  Future<void> speak(String message, String language);
}

class FlutterTurnAnnouncementService implements TurnAnnouncementService {
  FlutterTurnAnnouncementService() : _engine = FlutterTts();

  final FlutterTts _engine;

  @override
  Future<void> speak(String message, String language) async {
    await _engine.setLanguage(language == 'ur' ? 'ur-PK' : 'en-US');
    await _engine.setSpeechRate(0.45);
    await _engine.speak(message);
  }
}

final turnAnnouncementServiceProvider = Provider<TurnAnnouncementService>((
  ref,
) {
  return FlutterTurnAnnouncementService();
});
