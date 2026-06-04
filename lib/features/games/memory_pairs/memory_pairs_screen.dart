import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../shared/models/game_state.dart';
import '../../../shared/providers/providers.dart';
import '../../../shared/widgets/game_shell.dart';

class MemoryPairsScreen extends ConsumerStatefulWidget {
  const MemoryPairsScreen({super.key});

  @override
  ConsumerState<MemoryPairsScreen> createState() => _MemoryPairsScreenState();
}

class _MemoryPairsScreenState extends ConsumerState<MemoryPairsScreen> {
  final _random = Random();
  final String _alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZ";
  
  late List<_CardState> _cards;
  int _score = 0;
  final int _targetScore = 100; // Complete 2 rounds
  int _matchesFound = 0;
  bool _isPaused = false;
  
  int? _firstFlippedIndex;
  bool _isAnimating = false;

  @override
  void initState() {
    super.initState();
    _initGame();
  }

  void _initGame() {
    _score = 0;
    _nextRound();
  }

  void _nextRound() {
    _matchesFound = 0;
    _firstFlippedIndex = null;
    _isAnimating = false;
    
    // Select 4 random letters
    Set<String> selectedLetters = {};
    while(selectedLetters.length < 4) {
      selectedLetters.add(_alphabet[_random.nextInt(_alphabet.length)]);
    }
    
    // Create pairs
    List<String> pairs = [];
    for (var letter in selectedLetters) {
      pairs.add(letter);
      pairs.add(letter);
    }
    pairs.shuffle();
    
    _cards = pairs.map((l) => _CardState(letter: l)).toList();
  }

  void _onCardTap(int index) {
    if (_isPaused || _isAnimating || _cards[index].isMatched || _cards[index].isFlipped) return;

    ref.read(audioServiceProvider).playPop();
    
    setState(() {
      _cards[index].isFlipped = true;
    });

    if (_firstFlippedIndex == null) {
      _firstFlippedIndex = index;
    } else {
      _isAnimating = true;
      final firstIdx = _firstFlippedIndex!;
      final secondIdx = index;
      
      if (_cards[firstIdx].letter == _cards[secondIdx].letter) {
        // Match found
        ref.read(audioServiceProvider).playCorrect();
        Future.delayed(const Duration(milliseconds: 500), () {
          if (mounted) {
            setState(() {
              _cards[firstIdx].isMatched = true;
              _cards[secondIdx].isMatched = true;
              _matchesFound++;
              _score += 12;
              _firstFlippedIndex = null;
              _isAnimating = false;
              
              if (_matchesFound == 4) {
                if (_score >= _targetScore) {
                  Future.delayed(const Duration(milliseconds: 800), _completeGame);
                } else {
                  Future.delayed(const Duration(milliseconds: 1500), () {
                    if (mounted) setState(() => _nextRound());
                  });
                }
              }
            });
          }
        });
      } else {
        // No match
        ref.read(audioServiceProvider).playWrong();
        Future.delayed(const Duration(milliseconds: 1000), () {
          if (mounted) {
            setState(() {
              _cards[firstIdx].isFlipped = false;
              _cards[secondIdx].isFlipped = false;
              _firstFlippedIndex = null;
              _isAnimating = false;
            });
          }
        });
      }
    }
  }

  void _completeGame() {
    ref.read(audioServiceProvider).playWin();
    final stars = GameState.calculateStars(_score, _targetScore);
    ref.read(userProgressProvider.notifier).addGameResult('memory_pairs', stars);
    if (mounted) {
      context.go('/rewards', extra: {'gameId': 'memory_pairs', 'score': _score, 'stars': stars});
    }
  }

  @override
  Widget build(BuildContext context) {
    return GameShell(
      title: 'Memory Pairs',
      themeColor: const Color(0xFFF59E0B),
      isPaused: _isPaused,
      onPauseToggle: () {
        setState(() => _isPaused = !_isPaused);
      },
      onRestart: () => setState(() => _initGame()),
      score: _score,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: 0.8,
            ),
            itemCount: _cards.length,
            itemBuilder: (context, index) {
              final card = _cards[index];
              return GestureDetector(
                onTap: () => _onCardTap(index),
                child: TweenAnimationBuilder(
                  tween: Tween<double>(begin: 0, end: card.isFlipped ? pi : 0),
                  duration: const Duration(milliseconds: 300),
                  builder: (context, double value, child) {
                    bool isFront = value >= (pi / 2);
                    return Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.identity()
                        ..setEntry(3, 2, 0.001)
                        ..rotateY(value),
                      child: isFront
                          ? _buildFrontCard(card.letter, card.isMatched)
                          : _buildBackCard(),
                    );
                  },
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildFrontCard(String letter, bool isMatched) {
    return Container(
      decoration: BoxDecoration(
        color: isMatched ? Colors.grey.shade300 : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFF59E0B), width: 3),
        boxShadow: [
          if (!isMatched)
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 4,
              offset: const Offset(0, 2),
            )
        ],
      ),
      child: Transform(
        alignment: Alignment.center,
        transform: Matrix4.identity()..rotateY(pi),
        child: Center(
          child: Text(
            letter,
            style: TextStyle(
              fontSize: 40,
              fontWeight: FontWeight.bold,
              color: isMatched ? Colors.grey.shade500 : const Color(0xFFF59E0B),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBackCard() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF59E0B),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white, width: 3),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 4,
            offset: const Offset(0, 2),
          )
        ],
      ),
      child: const Center(
        child: Icon(Icons.help_outline, color: Colors.white, size: 40),
      ),
    );
  }
}

class _CardState {
  final String letter;
  bool isFlipped = false;
  bool isMatched = false;
  
  _CardState({required this.letter});
}
