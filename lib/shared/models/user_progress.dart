class UserProgress {
  int totalStars;
  Map<String, int> gameHighScores; // gameId -> best stars (1-3)
  Map<String, int> gamesPlayed; // gameId -> play count
  Set<String> unlockedBadges;

  // Settings
  bool soundEnabled;
  bool musicEnabled;
  String difficulty; // 'easy', 'medium', 'hard'
  int dailyLimitMinutes;
  String? pinHash;

  UserProgress({
    this.totalStars = 0,
    Map<String, int>? gameHighScores,
    Map<String, int>? gamesPlayed,
    Set<String>? unlockedBadges,
    this.soundEnabled = true,
    this.musicEnabled = true,
    this.difficulty = 'medium',
    this.dailyLimitMinutes = 45,
    this.pinHash,
  })  : gameHighScores = gameHighScores ?? {},
        gamesPlayed = gamesPlayed ?? {},
        unlockedBadges = unlockedBadges ?? {};

  void addGameResult(String gameId, int starsEarned) {
    final previousBest = gameHighScores[gameId] ?? 0;
    if (starsEarned > previousBest) {
      // Only add the difference to total
      totalStars += (starsEarned - previousBest);
      gameHighScores[gameId] = starsEarned;
    }
    gamesPlayed[gameId] = (gamesPlayed[gameId] ?? 0) + 1;
    _checkBadges();
  }

  void _checkBadges() {
    // Badge unlock conditions
    final badgeConditions = <String, bool Function()>{
      'first_star': () => totalStars >= 1,
      'star_collector': () => totalStars >= 10,
      'star_master': () => totalStars >= 30,
      'animal_expert': () => (gameHighScores['animal_match'] ?? 0) >= 3,
      'color_master': () =>
          (gameHighScores['color_match'] ?? 0) >= 3 &&
          (gameHighScores['color_mixing'] ?? 0) >= 3,
      'math_whiz': () =>
          (gameHighScores['puzzle_slider'] ?? 0) >= 3 &&
          (gameHighScores['connect_dots'] ?? 0) >= 3,
      'explorer': () => gamesPlayed.length >= 5,
      'champion': () => gamesPlayed.length >= 10,
      'perfectionist': () =>
          gameHighScores.values.where((s) => s == 3).length >= 5,
      'completionist': () => gameHighScores.length >= 15,
    };

    for (final entry in badgeConditions.entries) {
      if (entry.value()) {
        unlockedBadges.add(entry.key);
      }
    }
  }

  void reset() {
    totalStars = 0;
    gameHighScores.clear();
    gamesPlayed.clear();
    unlockedBadges.clear();
  }

  Map<String, dynamic> toJson() {
    return {
      'totalStars': totalStars,
      'gameHighScores': gameHighScores,
      'gamesPlayed': gamesPlayed,
      'unlockedBadges': unlockedBadges.toList(),
      'soundEnabled': soundEnabled,
      'musicEnabled': musicEnabled,
      'difficulty': difficulty,
      'dailyLimitMinutes': dailyLimitMinutes,
      'pinHash': pinHash,
    };
  }

  factory UserProgress.fromJson(Map<String, dynamic> json) {
    return UserProgress(
      totalStars: json['totalStars'] as int? ?? 0,
      gameHighScores:
          Map<String, int>.from(json['gameHighScores'] as Map? ?? {}),
      gamesPlayed: Map<String, int>.from(json['gamesPlayed'] as Map? ?? {}),
      unlockedBadges:
          Set<String>.from(json['unlockedBadges'] as List? ?? []),
      soundEnabled: json['soundEnabled'] as bool? ?? true,
      musicEnabled: json['musicEnabled'] as bool? ?? true,
      difficulty: json['difficulty'] as String? ?? 'medium',
      dailyLimitMinutes: json['dailyLimitMinutes'] as int? ?? 45,
      pinHash: json['pinHash'] as String?,
    );
  }
}
