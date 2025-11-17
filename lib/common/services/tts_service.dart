import 'package:flutter_tts/flutter_tts.dart';

/// Text-to-Speech service supporting multiple languages
/// Provides speech synthesis for language learning
class TTSService {
  final FlutterTts _flutterTts = FlutterTts();
  bool _isInitialized = false;

  /// Map language codes to TTS language identifiers
  final Map<String, String> _languageMap = {
    'en': 'en-US',
    'es': 'es-ES',
    'fr': 'fr-FR',
    'de': 'de-DE',
    'it': 'it-IT',
    'pt': 'pt-BR',
    'zh': 'zh-CN',
    'ja': 'ja-JP',
    'ko': 'ko-KR',
    'ar': 'ar-SA',
    'ru': 'ru-RU',
    'hi': 'hi-IN',
    'th': 'th-TH',
    'vi': 'vi-VN',
    'id': 'id-ID',
    'tr': 'tr-TR',
    'pl': 'pl-PL',
    'nl': 'nl-NL',
    'sv': 'sv-SE',
    'no': 'no-NO',
    'da': 'da-DK',
    'fi': 'fi-FI',
    'cs': 'cs-CZ',
    'el': 'el-GR',
    'he': 'he-IL',
    'uk': 'uk-UA',
    'ro': 'ro-RO',
    'hu': 'hu-HU',
    'sk': 'sk-SK',
    'bg': 'bg-BG',
    'hr': 'hr-HR',
    'sr': 'sr-RS',
    'bn': 'bn-IN',
    'ta': 'ta-IN',
    'te': 'te-IN',
    'mr': 'mr-IN',
    'ur': 'ur-PK',
    'fa': 'fa-IR',
    'sw': 'sw-KE',
    'am': 'am-ET',
    'km': 'km-KH',
    'ms': 'ms-MY',
    'lo': 'lo-LA',
    'fil': 'fil-PH',
    'my': 'my-MM',
  };

  /// Initialize the TTS service
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      await _flutterTts.setVolume(1.0);
      await _flutterTts.setSpeechRate(0.5); // Slower for language learning
      await _flutterTts.setPitch(1.0);

      // Set completion handler
      _flutterTts.setCompletionHandler(() {
        // Handle completion if needed
      });

      // Set error handler
      _flutterTts.setErrorHandler((msg) {
        print('TTS Error: $msg');
      });

      _isInitialized = true;
    } catch (e) {
      print('Failed to initialize TTS: $e');
      throw Exception('TTS initialization failed: $e');
    }
  }

  /// Speak text in the specified language
  ///
  /// [text] - The text to speak
  /// [languageCode] - ISO 639-1 language code (e.g., 'en', 'es', 'fr')
  Future<void> speak(String text, String languageCode) async {
    if (!_isInitialized) {
      await initialize();
    }

    try {
      final ttsLanguage = _languageMap[languageCode] ?? 'en-US';
      await _flutterTts.setLanguage(ttsLanguage);
      await _flutterTts.speak(text);
    } catch (e) {
      print('Failed to speak: $e');
      throw Exception('TTS speak failed: $e');
    }
  }

  /// Speak text with custom speech rate
  ///
  /// [text] - The text to speak
  /// [languageCode] - ISO 639-1 language code
  /// [rate] - Speech rate (0.0 to 1.0, where 0.5 is normal)
  Future<void> speakWithRate(
      String text, String languageCode, double rate) async {
    if (!_isInitialized) {
      await initialize();
    }

    try {
      final ttsLanguage = _languageMap[languageCode] ?? 'en-US';
      await _flutterTts.setLanguage(ttsLanguage);
      await _flutterTts.setSpeechRate(rate);
      await _flutterTts.speak(text);
      // Reset to default rate
      await _flutterTts.setSpeechRate(0.5);
    } catch (e) {
      print('Failed to speak with custom rate: $e');
      throw Exception('TTS speak with rate failed: $e');
    }
  }

  /// Stop current speech
  Future<void> stop() async {
    try {
      await _flutterTts.stop();
    } catch (e) {
      print('Failed to stop TTS: $e');
    }
  }

  /// Pause current speech
  Future<void> pause() async {
    try {
      await _flutterTts.pause();
    } catch (e) {
      print('Failed to pause TTS: $e');
    }
  }

  /// Get list of available languages on the device
  Future<List<String>> getAvailableLanguages() async {
    try {
      final languages = await _flutterTts.getLanguages;
      if (languages is List) {
        return languages.cast<String>();
      }
      return [];
    } catch (e) {
      print('Failed to get available languages: $e');
      return [];
    }
  }

  /// Check if a specific language is supported on the device
  ///
  /// [languageCode] - ISO 639-1 language code to check
  Future<bool> isLanguageSupported(String languageCode) async {
    try {
      final languages = await getAvailableLanguages();
      final ttsLanguage = _languageMap[languageCode];
      return ttsLanguage != null && languages.contains(ttsLanguage);
    } catch (e) {
      print('Failed to check language support: $e');
      return false;
    }
  }

  /// Get voices available for a specific language
  ///
  /// [languageCode] - ISO 639-1 language code
  Future<List<Map>> getVoicesForLanguage(String languageCode) async {
    try {
      final ttsLanguage = _languageMap[languageCode];
      if (ttsLanguage == null) return [];

      final voices = await _flutterTts.getVoices;
      if (voices is List) {
        return voices
            .cast<Map>()
            .where((voice) => voice['locale'].toString().startsWith(ttsLanguage))
            .toList();
      }
      return [];
    } catch (e) {
      print('Failed to get voices: $e');
      return [];
    }
  }

  /// Set specific voice by name
  ///
  /// [voiceName] - Name of the voice to use
  Future<void> setVoice(String voiceName) async {
    try {
      await _flutterTts.setVoice({'name': voiceName, 'locale': ''});
    } catch (e) {
      print('Failed to set voice: $e');
    }
  }

  /// Set volume for TTS
  ///
  /// [volume] - Volume level (0.0 to 1.0)
  Future<void> setVolume(double volume) async {
    try {
      await _flutterTts.setVolume(volume);
    } catch (e) {
      print('Failed to set volume: $e');
    }
  }

  /// Set pitch for TTS
  ///
  /// [pitch] - Pitch level (0.5 to 2.0, where 1.0 is normal)
  Future<void> setPitch(double pitch) async {
    try {
      await _flutterTts.setPitch(pitch);
    } catch (e) {
      print('Failed to set pitch: $e');
    }
  }

  /// Get the TTS language code for a given ISO 639-1 code
  ///
  /// Returns null if the language is not mapped
  String? getTTSLanguageCode(String languageCode) {
    return _languageMap[languageCode];
  }

  /// Dispose the TTS service
  void dispose() {
    _flutterTts.stop();
    _isInitialized = false;
  }
}
