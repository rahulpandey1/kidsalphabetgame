enum Difficulty { easy, medium, hard }

extension DifficultyLabel on Difficulty {
  String get label {
    switch (this) {
      case Difficulty.easy:
        return 'Easy (Ages 3-4)';
      case Difficulty.medium:
        return 'Medium (Ages 5-6)';
      case Difficulty.hard:
        return 'Hard (Ages 7-8)';
    }
  }
}

class GameState {
  final String gameId;
  final Difficulty difficulty;
  final int score;
  final int moves;
  final bool isPaused;
  final bool isComplete;
  final int starsEarned; // 0-3
  final Duration elapsed;

  const GameState({
    required this.gameId,
    this.difficulty = Difficulty.medium,
    this.score = 0,
    this.moves = 0,
    this.isPaused = false,
    this.isComplete = false,
    this.starsEarned = 0,
    this.elapsed = Duration.zero,
  });

  GameState copyWith({
    String? gameId,
    Difficulty? difficulty,
    int? score,
    int? moves,
    bool? isPaused,
    bool? isComplete,
    int? starsEarned,
    Duration? elapsed,
  }) {
    return GameState(
      gameId: gameId ?? this.gameId,
      difficulty: difficulty ?? this.difficulty,
      score: score ?? this.score,
      moves: moves ?? this.moves,
      isPaused: isPaused ?? this.isPaused,
      isComplete: isComplete ?? this.isComplete,
      starsEarned: starsEarned ?? this.starsEarned,
      elapsed: elapsed ?? this.elapsed,
    );
  }

  /// Calculate stars based on score percentage
  static int calculateStars(int score, int maxScore) {
    if (maxScore == 0) return 0;
    final ratio = score / maxScore;
    if (ratio >= 0.9) return 3;
    if (ratio >= 0.6) return 2;
    if (ratio > 0) return 1;
    return 0;
  }
}
