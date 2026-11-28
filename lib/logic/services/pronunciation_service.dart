import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Offline Text-to-Speech pronunciation service specifically tuned for
/// Indian English accent ('en-IN') in a clear, friendly lady voice.
class PronunciationService {
  static PronunciationService? _instance;
  static PronunciationService get instance =>
      _instance ??= PronunciationService._();

  PronunciationService._();

  FlutterTts? _flutterTts;
  bool _isInitialized = false;
  bool _isSpeaking = false;
  String? _currentlySpeakingText;
  String? _currentSlotId;

  bool get isSpeaking => _isSpeaking;
  String? get currentlySpeakingText => _currentlySpeakingText;
  String? get currentSlotId => _currentSlotId;

  VoidCallback? onStateChanged;

  /// Initializes TTS with Indian English ('en-IN') and a female voice.
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      _flutterTts = FlutterTts();

      // Configure Indian English language first
      await _flutterTts!.setLanguage('en-IN');

      // Set kid-friendly clear pacing and natural lady pitch
      if (!kIsWeb && Platform.isAndroid) {
        await _flutterTts!.setSpeechRate(0.50);
        await _flutterTts!.setPitch(1.10);
      } else {
        await _flutterTts!.setSpeechRate(0.45);
        await _flutterTts!.setPitch(1.06);
      }
      await _flutterTts!.setVolume(1.0);

      // Query available platform voices and select an Indian English female voice.
      // IMPORTANT on Windows: setLanguage('en-IN') alone may pick Ravi (male),
      // so calling setVoice with Heera (female) overrides it cleanly.
      // On Android Google TTS: 'en-in-x-enc' & 'en-in-x-ahp' are female;
      // 'en-in-x-end' & 'en-in-x-ene' are male.
      try {
        final dynamic voices = await _flutterTts!.getVoices;
        if (voices is List) {
          Map<dynamic, dynamic>? selectedVoice;
          int bestScore = -1;

          for (final voice in voices) {
            if (voice is! Map) continue;
            final locale = (voice['locale'] ?? '')
                .toString()
                .toLowerCase()
                .replaceAll('_', '-');
            final name = (voice['name'] ?? '').toString().toLowerCase();
            final gender = (voice['gender'] ?? '').toString().toLowerCase();
            final networkReq = (voice['network_required'] ?? '0').toString();

            if (!locale.contains('en-in') && !name.contains('en-in')) {
              continue;
            }

            // Explicitly deprioritize known male voices
            final isKnownMale = gender == 'male' ||
                name.contains('ravi') ||
                name.contains('rishi') ||
                name.contains('prabhat') ||
                name.contains('en-in-x-end') ||
                name.contains('en-in-x-ene') ||
                name.contains('smtm') ||
                RegExp(r'[_-]m\d*$').hasMatch(name);

            // Explicitly prioritize known Indian English female voices
            final isKnownFemale = gender == 'female' ||
                name.contains('female') ||
                name.contains('heera') ||
                name.contains('veena') ||
                name.contains('neerja') ||
                name.contains('lekha') ||
                name.contains('priya') ||
                name.contains('kanya') ||
                name.contains('en-in-x-enc') ||
                name.contains('en-in-x-ahp') ||
                name.contains('cfl') ||
                name.contains('smtf') ||
                RegExp(r'[_-]f\d*$').hasMatch(name);

            int score = 10;
            if (isKnownFemale) score += 100;
            if (!isKnownMale) score += 30;
            if (networkReq == '0') score += 15; // Prefer offline local voice
            if (locale == 'en-in') score += 5;

            if (score > bestScore) {
              bestScore = score;
              selectedVoice = voice;
            }
          }

          if (selectedVoice != null) {
            await _flutterTts!.setVoice({
              'name': selectedVoice['name'].toString(),
              'locale': selectedVoice['locale'].toString(),
            });
          }
        }
      } catch (_) {
        // Fallback to setLanguage('en-IN') remains active
      }

      _flutterTts!.setStartHandler(() {
        _isSpeaking = true;
        onStateChanged?.call();
      });

      _flutterTts!.setCompletionHandler(() {
        _isSpeaking = false;
        _currentlySpeakingText = null;
        _currentSlotId = null;
        onStateChanged?.call();
      });

      _flutterTts!.setCancelHandler(() {
        // Only clear speaking state if we weren't mid-switch to a new utterance
        _isSpeaking = false;
        _currentlySpeakingText = null;
        _currentSlotId = null;
        onStateChanged?.call();
      });

      _flutterTts!.setErrorHandler((dynamic msg) {
        _isSpeaking = false;
        _currentlySpeakingText = null;
        _currentSlotId = null;
        onStateChanged?.call();
      });

      _isInitialized = true;
    } catch (e) {
      debugPrint('[PronunciationService] TTS initialization failed: $e');
    }
  }

  /// Speaks the given text in Indian English lady voice.
  Future<void> speak(String text, {String? slotId}) async {
    final clean = text.trim();
    if (clean.isEmpty) return;

    try {
      if (!_isInitialized) {
        await initialize();
      }

      if (_flutterTts != null) {
        if (_isSpeaking) {
          await _flutterTts!.stop();
          await Future<void>.delayed(const Duration(milliseconds: 30));
        }

        _currentlySpeakingText = clean;
        _currentSlotId = slotId;
        _isSpeaking = true;
        onStateChanged?.call();

        await _flutterTts!.speak(clean);
      }
    } catch (e) {
      _isSpeaking = false;
      _currentlySpeakingText = null;
      _currentSlotId = null;
      onStateChanged?.call();
      debugPrint('[PronunciationService] Speak error: $e');
    }
  }

  /// Stops current speech output immediately without blocking callers.
  Future<void> stop() async {
    _isSpeaking = false;
    _currentlySpeakingText = null;
    _currentSlotId = null;
    onStateChanged?.call();
    try {
      if (_flutterTts != null) {
        await _flutterTts!.stop();
      }
    } catch (_) {}
  }

  void dispose() {
    try {
      _flutterTts?.stop();
    } catch (_) {}
  }
}
