import 'package:flutter/material.dart';

enum GameCategory { memory, reflexes, art, logic, tracing, adventure }

class GameInfo {
  final String id;
  final String name;
  final GameCategory category;
  final IconData icon;
  final Color color;
  final String description;
  final String imagePath;

  const GameInfo({
    required this.id,
    required this.name,
    required this.category,
    required this.icon,
    required this.color,
    required this.description,
    required this.imagePath,
  });

  String get categoryLabel {
    switch (category) {
      case GameCategory.memory:
        return 'Memory';
      case GameCategory.reflexes:
        return 'Reflexes';
      case GameCategory.art:
        return 'Art';
      case GameCategory.logic:
        return 'Logic';
      case GameCategory.tracing:
        return 'Tracing';
      case GameCategory.adventure:
        return 'Adventure';
    }
  }
}

const List<GameInfo> allGames = [
  GameInfo(
    id: 'alphabet_pop',
    name: 'Alphabet Pop',
    category: GameCategory.reflexes,
    icon: Icons.bubble_chart,
    color: Color(0xFF3B82F6),
    description: 'Pop the floating letters!',
    imagePath: 'assets/images/alphabet_pop.png',
  ),
  GameInfo(
    id: 'alphabet_match',
    name: 'Alphabet Match',
    category: GameCategory.memory,
    icon: Icons.sort_by_alpha,
    color: Color(0xFFEC4899),
    description: 'Find the matching letter!',
    imagePath: 'assets/images/alphabet_match.png',
  ),
  GameInfo(
    id: 'musical_abc',
    name: 'Musical Alphabet',
    category: GameCategory.art,
    icon: Icons.music_note,
    color: Color(0xFFF59E0B),
    description: 'Play the alphabet piano!',
    imagePath: 'assets/images/musical_abc.png',
  ),
  GameInfo(
    id: 'word_builder',
    name: 'Word Builder',
    category: GameCategory.logic,
    icon: Icons.text_fields,
    color: Color(0xFF8B5CF6),
    description: 'Find the missing letter!',
    imagePath: 'assets/images/word_builder.png',
  ),
  GameInfo(
    id: 'letter_tracing',
    name: 'Letter Tracing',
    category: GameCategory.tracing,
    icon: Icons.gesture,
    color: Color(0xFF10B981),
    description: 'Trace the letters!',
    imagePath: 'assets/images/letter_tracing.png',
  ),
  GameInfo(
    id: 'alphabet_sequence',
    name: 'ABC Sequence',
    category: GameCategory.logic,
    icon: Icons.linear_scale,
    color: Color(0xFFEF4444),
    description: 'What comes next?',
    imagePath: 'assets/images/abc_sequence.png',
  ),
  GameInfo(
    id: 'memory_pairs',
    name: 'Memory Pairs',
    category: GameCategory.memory,
    icon: Icons.view_module,
    color: Color(0xFFF59E0B),
    description: 'Match the letters!',
    imagePath: 'assets/images/memory_pairs.png',
  ),
];
