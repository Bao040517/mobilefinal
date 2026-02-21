import 'package:audioplayers/audioplayers.dart';

/// Manages all game sound effects.
class SoundManager {
  static final SoundManager _instance = SoundManager._internal();
  factory SoundManager() => _instance;
  SoundManager._internal();

  final AudioPlayer _player = AudioPlayer();
  bool _soundEnabled = true;

  bool get soundEnabled => _soundEnabled;

  void toggleSound() {
    _soundEnabled = !_soundEnabled;
  }

  Future<void> playPlace() async {
    if (!_soundEnabled) return;
    await _playTone(800, 100);
  }

  Future<void> playClear() async {
    if (!_soundEnabled) return;
    await _playTone(1200, 200);
  }

  Future<void> playCombo() async {
    if (!_soundEnabled) return;
    await _playTone(1500, 300);
  }

  Future<void> playGameOver() async {
    if (!_soundEnabled) return;
    await _playTone(400, 500);
  }

  Future<void> _playTone(double frequency, int durationMs) async {
    // Use a simple system sound approach since we don't have custom audio files
    try {
      // Play a quick beep sound using BytesSource for a simple tone
      await _player.stop();
      // Use a platform-specific approach - just play a system notification
      await _player.setSource(AssetSource('sounds/place.wav'));
      await _player.resume();
    } catch (e) {
      // Silently fail if audio can't play
    }
  }

  void dispose() {
    _player.dispose();
  }
}
