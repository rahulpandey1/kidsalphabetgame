import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user_progress.dart';
import '../services/audio_service.dart';
import '../services/storage_service.dart';

final storageServiceProvider = Provider<StorageService>((ref) {
  return StorageService();
});

final audioServiceProvider = Provider<AudioService>((ref) {
  final audio = AudioService();
  
  // Initialize with current value
  audio.enabled = ref.read(userProgressProvider).soundEnabled;
  
  // Keep audio enabled state in sync with user settings
  ref.listen<UserProgress>(userProgressProvider, (previous, next) {
    if (previous?.soundEnabled != next.soundEnabled) {
      audio.enabled = next.soundEnabled;
    }
  });
  
  ref.onDispose(() => audio.dispose());
  return audio;
});

final userProgressProvider =
    StateNotifierProvider<UserProgressNotifier, UserProgress>((ref) {
  final storage = ref.watch(storageServiceProvider);
  return UserProgressNotifier(storage);
});

class UserProgressNotifier extends StateNotifier<UserProgress> {
  final StorageService _storage;

  UserProgressNotifier(this._storage) : super(UserProgress()) {
    _load();
  }

  void _load() {
    state = _storage.loadProgress();
  }

  Future<void> addGameResult(String gameId, int starsEarned) async {
    // Avoid direct mutation of state
    final newState = UserProgress.fromJson(state.toJson());
    newState.addGameResult(gameId, starsEarned);
    state = newState;
    await _storage.saveProgress(state);
  }

  Future<void> updateSettings({
    bool? soundEnabled,
    bool? musicEnabled,
    String? difficulty,
    int? dailyLimitMinutes,
    String? pinHash,
  }) async {
    final newState = UserProgress.fromJson(state.toJson());
    if (soundEnabled != null) newState.soundEnabled = soundEnabled;
    if (musicEnabled != null) newState.musicEnabled = musicEnabled;
    if (difficulty != null) newState.difficulty = difficulty;
    if (dailyLimitMinutes != null) newState.dailyLimitMinutes = dailyLimitMinutes;
    if (pinHash != null) newState.pinHash = pinHash;
    state = newState;
    await _storage.saveProgress(state);
  }

  Future<void> resetProgress() async {
    state.reset();
    state = UserProgress.fromJson(state.toJson());
    await _storage.saveProgress(state);
  }
}
