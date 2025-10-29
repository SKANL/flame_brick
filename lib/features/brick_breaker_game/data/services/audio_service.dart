// audio_service.dart
// This file provides a service for playing background music and sound effects.

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

class AudioService {
  late AudioPlayer _bgmPlayer; // Audio player for background music.
  late AudioPlayer _sfxPlayer; // Audio player for sound effects.

  // Initializes the audio players.
  Future<void> init() async {
  // Use default players. Asset path normalization and explicit setSource minimize
  // platform errors on Android (MEDIA_ERROR_UNKNOWN).
  _bgmPlayer = AudioPlayer();
  _sfxPlayer = AudioPlayer();
    // Optional: Configure players (e.g., volume).
  }

  // Plays background music in a loop.
  Future<void> playBGM(String assetPath) async {
    try {
      final normalized = _normalizeAssetPath(assetPath);
      await _bgmPlayer.setReleaseMode(ReleaseMode.loop);
      // setSource is preferred to ensure the source is set before playback
      await _bgmPlayer.setSource(AssetSource(normalized));
      await _bgmPlayer.resume();
    } catch (e, st) {
      if (kDebugMode) {
        // ignore: avoid_print
        print('AudioService.playBGM error: $e\n$st');
      }
    }
  }

  // Stops the background music.
  Future<void> stopBGM() async {
    try {
      await _bgmPlayer.stop();
    } catch (e) {
      if (kDebugMode) {
        // ignore: avoid_print
        print('AudioService.stopBGM error: $e');
      }
    }
  }

  // Plays a sound effect once.
  Future<void> playSFX(String assetPath) async {
    try {
      final normalized = _normalizeAssetPath(assetPath);
      // For short effects it's better to set the source and then resume/play
      await _sfxPlayer.setSource(AssetSource(normalized));
      await _sfxPlayer.resume();
    } catch (e, st) {
      if (kDebugMode) {
        // ignore: avoid_print
        print('AudioService.playSFX error: $e\n$st');
      }
    }
  }

  // Disposes of the audio players to release resources.
  void dispose() {
    try {
      _bgmPlayer.dispose();
    } catch (_) {}
    try {
      _sfxPlayer.dispose();
    } catch (_) {}
  }

  // Ensure asset path includes the leading 'assets/' segment expected by Flutter asset keys.
  // The app calls paths like 'audio/background_retro.mp3', so normalize to 'assets/audio/...'
    // The app calls paths like 'audio/... or audio_v2/...', so normalize to 'assets/<path>'
    // e.g. 'audio_v2/brick_hit.mp3' -> 'assets/audio_v2/brick_hit.mp3'
  String _normalizeAssetPath(String assetPath) {
    if (assetPath.startsWith('assets/')) return assetPath;
    if (assetPath.startsWith('/')) assetPath = assetPath.substring(1);
    return 'assets/$assetPath';
  }
}