import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';

abstract interface class TurnAnnouncementService {
  Future<void> speak(String message, String language);
  Future<void> stop();
}

class FlutterTurnAnnouncementService implements TurnAnnouncementService {
  FlutterTurnAnnouncementService() : _engine = FlutterTts();

  final FlutterTts _engine;
  String? _lastMessage;

  @override
  Future<void> speak(String message, String language) async {
    if (_lastMessage == message) return;
    _lastMessage = message;
    await _engine.setLanguage(language == 'ur' ? 'ur-PK' : 'en-US');
    await _engine.setSpeechRate(0.45);
    await _engine.speak(message);
  }

  @override
  Future<void> stop() async {
    _lastMessage = null;
    await _engine.stop();
  }
}

final turnAnnouncementServiceProvider = Provider<TurnAnnouncementService>((
  ref,
) {
  return FlutterTurnAnnouncementService();
});
