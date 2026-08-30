import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TtsService {
  static final TtsService _instance = TtsService._internal();
  factory TtsService() => _instance;
  TtsService._internal();

  final FlutterTts _flutterTts = FlutterTts();
  bool _isFemale = true;
  double _speechRate = 0.5;

  bool get isFemale => _isFemale;
  double get speechRate => _speechRate;
  FlutterTts get flutterTts => _flutterTts;

  static const String _prefIsFemaleKey = 'tts_is_female';
  static const String _prefSpeechRateKey = 'tts_speech_rate';

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _isFemale = prefs.getBool(_prefIsFemaleKey) ?? true;
    _speechRate = prefs.getDouble(_prefSpeechRateKey) ?? 0.5;

    await _flutterTts.setLanguage("vi-VN");
    await updateVoice();
    await _flutterTts.setSpeechRate(_speechRate);
  }

  Future<void> setGender(bool isFemale) async {
    _isFemale = isFemale;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_prefIsFemaleKey, isFemale);
    await updateVoice();
  }

  Future<void> setSpeechRate(double rate) async {
    _speechRate = rate;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_prefSpeechRateKey, rate);
    await _flutterTts.setSpeechRate(rate);
  }

  Future<void> updateVoice() async {
    if (_isFemale) {
      await _setFemaleVoice();
    } else {
      await _setMaleVoice();
    }
  }

  Future<void> _setFemaleVoice() async {
    try {
      final dynamic voices = await _flutterTts.getVoices;
      if (voices is List) {
        final viVoices = voices.where((voice) {
          if (voice is Map) {
            final locale = (voice['locale'] ?? '').toString().toLowerCase();
            return locale == 'vi-vn' || locale == 'vi_vn';
          }
          return false;
        }).toList();

        if (viVoices.isNotEmpty) {
          dynamic selectedVoice;
          
          // 1. Lọc theo explicit gender tag (iOS/macOS)
          for (final voice in viVoices) {
            if (voice is Map) {
              final gender = (voice['gender'] ?? '').toString().toLowerCase();
              if (gender == 'female') {
                selectedVoice = voice;
                break;
              }
            }
          }
          
          // 2. Tìm theo tên chứa 'female'
          if (selectedVoice == null) {
            for (final voice in viVoices) {
              if (voice is Map) {
                final name = (voice['name'] ?? '').toString().toLowerCase();
                if (name.contains('female')) {
                  selectedVoice = voice;
                  break;
                }
              }
            }
          }
          
          // 3. Tìm theo các định danh giọng nữ Google TTS phổ biến
          if (selectedVoice == null) {
            final femaleIdentifiers = ['gfb', 'gft', 'vic', 'vie', 'standard-a', 'standard-c', 'wavenet-a', 'wavenet-c', 'neural2-a', 'linh'];
            for (final id in femaleIdentifiers) {
              for (final voice in viVoices) {
                if (voice is Map) {
                  final name = (voice['name'] ?? '').toString().toLowerCase();
                  if (name.contains(id)) {
                    selectedVoice = voice;
                    break;
                  }
                }
              }
              if (selectedVoice != null) break;
            }
          }

          // 4. Mặc định tránh các giọng nam
          if (selectedVoice == null) {
            for (final voice in viVoices) {
              if (voice is Map) {
                final name = (voice['name'] ?? '').toString().toLowerCase();
                if (!name.contains('male') && !name.contains('vid') && !name.contains('vif')) {
                  selectedVoice = voice;
                  break;
                }
              }
            }
          }

          // 5. Chọn giọng đầu tiên nếu không khớp gì
          selectedVoice ??= viVoices.first;

          if (selectedVoice is Map) {
            final voiceName = selectedVoice['name']?.toString() ?? '';
            final voiceLocale = selectedVoice['locale']?.toString() ?? 'vi-VN';
            await _flutterTts.setVoice({"name": voiceName, "locale": voiceLocale});
            debugPrint('TTS: Đã chọn giọng Nữ: $voiceName ($voiceLocale)');
          }
        }
      }
    } catch (e) {
      debugPrint('Lỗi thiết lập giọng nữ: $e');
    }
  }

  Future<void> _setMaleVoice() async {
    try {
      final dynamic voices = await _flutterTts.getVoices;
      if (voices is List) {
        final viVoices = voices.where((voice) {
          if (voice is Map) {
            final locale = (voice['locale'] ?? '').toString().toLowerCase();
            return locale == 'vi-vn' || locale == 'vi_vn';
          }
          return false;
        }).toList();

        if (viVoices.isNotEmpty) {
          dynamic selectedVoice;
          
          // 1. Lọc theo explicit gender tag (iOS/macOS)
          for (final voice in viVoices) {
            if (voice is Map) {
              final gender = (voice['gender'] ?? '').toString().toLowerCase();
              if (gender == 'male') {
                selectedVoice = voice;
                break;
              }
            }
          }
          
          // 2. Tìm theo tên chứa 'male'
          if (selectedVoice == null) {
            for (final voice in viVoices) {
              if (voice is Map) {
                final name = (voice['name'] ?? '').toString().toLowerCase();
                if (name.contains('male')) {
                  selectedVoice = voice;
                  break;
                }
              }
            }
          }
          
          // 3. Tìm theo các định danh giọng nam Google TTS phổ biến
          if (selectedVoice == null) {
            final maleIdentifiers = ['vid', 'vif', 'standard-b', 'standard-d', 'wavenet-b', 'wavenet-d', 'neural2-d'];
            for (final id in maleIdentifiers) {
              for (final voice in viVoices) {
                if (voice is Map) {
                  final name = (voice['name'] ?? '').toString().toLowerCase();
                  if (name.contains(id)) {
                    selectedVoice = voice;
                    break;
                  }
                }
              }
              if (selectedVoice != null) break;
            }
          }

          // 4. Mặc định tránh các giọng nữ
          if (selectedVoice == null) {
            for (final voice in viVoices) {
              if (voice is Map) {
                final name = (voice['name'] ?? '').toString().toLowerCase();
                if (!name.contains('female') && !name.contains('gfb') && !name.contains('gft') && !name.contains('vic') && !name.contains('vie')) {
                  selectedVoice = voice;
                  break;
                }
              }
            }
          }

          // 5. Chọn giọng đầu tiên nếu không khớp gì
          selectedVoice ??= viVoices.first;

          if (selectedVoice is Map) {
            final voiceName = selectedVoice['name']?.toString() ?? '';
            final voiceLocale = selectedVoice['locale']?.toString() ?? 'vi-VN';
            await _flutterTts.setVoice({"name": voiceName, "locale": voiceLocale});
            debugPrint('TTS: Đã chọn giọng Nam: $voiceName ($voiceLocale)');
          }
        }
      }
    } catch (e) {
      debugPrint('Lỗi thiết lập giọng nam: $e');
    }
  }

  Future<void> speak(String text) async {
    if (text.isEmpty) return;
    try {
      await _flutterTts.setLanguage("vi-VN");
      await _flutterTts.setSpeechRate(_speechRate);
      await _flutterTts.setVolume(1.0);
      await _flutterTts.setPitch(1.0);
      final result = await _flutterTts.speak(text);
      if (result != 1) {
        // Fallback: thử ngôn ngữ khác nếu vi-VN không hoạt động
        await _flutterTts.setLanguage("en-US");
        await _flutterTts.speak(text);
      }
    } catch (e) {
      debugPrint('TTS Error: $e');
    }
  }

  Future<void> stop() async {
    await _flutterTts.stop();
  }
}
