import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/user_progress.dart';

class StorageService {
  static const String _boxName = 'fun_learning_games';
  static const String _progressKey = 'user_progress';

  late Box _box;

  Future<void> init() async {
    await Hive.initFlutter();
    _box = await Hive.openBox(_boxName);
  }

  UserProgress loadProgress() {
    final raw = _box.get(_progressKey);
    if (raw == null) return UserProgress();
    try {
      final map = Map<String, dynamic>.from(jsonDecode(raw as String));
      return UserProgress.fromJson(map);
    } catch (_) {
      return UserProgress();
    }
  }

  Future<void> saveProgress(UserProgress progress) async {
    await _box.put(_progressKey, jsonEncode(progress.toJson()));
  }

  Future<void> clearAll() async {
    await _box.clear();
  }
}
