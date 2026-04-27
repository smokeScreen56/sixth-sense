import 'dart:async';
import 'package:flutter/services.dart';
import '../models/sound_event.dart';

class HapticService {
  static final HapticService _instance = HapticService._internal();
  factory HapticService() => _instance;
  HapticService._internal();

  static const _channel = MethodChannel('sixth_sense/haptics');
  bool _enabled = true;
  Timer? _continuousTimer;

  void setEnabled(bool value) => _enabled = value;

  Future<void> play(SoundEvent event) async {
    if (!_enabled) return;
    _continuousTimer?.cancel();

    switch (event.profile.hapticPattern) {
      case HapticPattern.singleTap:
      // Speech — one clean tap
        await _vibrate(pattern: [0, 80], amplitudes: [0, 180]);

      case HapticPattern.doubleTap:
      // Knock, clap — two distinct hits
        await _vibrate(
          pattern: [0, 100, 100, 100],
          amplitudes: [0, 220, 0, 220],
        );

      case HapticPattern.rapidPulse:
      // Siren, alarm — rapid staccato
        await _vibrate(
          pattern: [0, 60, 40, 60, 40, 60, 40, 60, 40, 60],
          amplitudes: [0, 255, 0, 200, 0, 255, 0, 200, 0, 255],
        );

      case HapticPattern.continuousWave:
      // Rain, music — rolling soft wave
        _startContinuousWave();

      case HapticPattern.longBurst:
      // Thunder, explosion — heavy slam + echo
        await _vibrate(
          pattern: [0, 400, 80, 200],
          amplitudes: [0, 255, 0, 160],
        );
    }
  }

  Future<void> _vibrate({
    required List<int> pattern,
    required List<int> amplitudes,
  }) async {
    try {
      await _channel.invokeMethod('vibrate', {
        'pattern': pattern,
        'amplitudes': amplitudes,
        'repeat': -1,
      });
    } catch (_) {
      await HapticFeedback.heavyImpact();
    }
  }

  void _startContinuousWave() {
    int tick = 0;
    _continuousTimer = Timer.periodic(const Duration(milliseconds: 350), (t) async {
      try {
        final amp = tick.isEven ? 130 : 70;
        await _channel.invokeMethod('vibrate', {
          'pattern': [0, 180],
          'amplitudes': [0, amp],
          'repeat': -1,
        });
      } catch (_) {
        await HapticFeedback.selectionClick();
      }
      tick++;
      if (tick >= 8) t.cancel();
    });
  }

  void stopContinuous() {
    _continuousTimer?.cancel();
    _continuousTimer = null;
  }
}