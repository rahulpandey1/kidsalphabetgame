import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../shared/models/game_state.dart';
import '../../../shared/providers/providers.dart';
import '../../../shared/widgets/game_shell.dart';

class MusicalAbcScreen extends ConsumerStatefulWidget {
  const MusicalAbcScreen({super.key});

  @override
  ConsumerState<MusicalAbcScreen> createState() => _MusicalAbcScreenState();
}

class _MusicalAbcScreenState extends ConsumerState<MusicalAbcScreen> {
  final String _alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZ";
  final Map<String, bool> _glowing = {};
  int _score = 0;
  final int _targetScore = 130; // 26 letters * 5 points each

  @override
  void initState() {
    super.initState();
    _initGame();
  }

  void _initGame() {
    setState(() {
      _score = 0;
      _glowing.clear();
      for (var char in _alphabet.split('')) {
        _glowing[char] = false;
      }
    });
  }

  void _onLetterTap(String letter) {
    if (_glowing[letter] == true) return;

    ref.read(audioServiceProvider).playPhonetic(letter);
    // Also play a piano-like tone based on letter index
    ref.read(audioServiceProvider).playTap();

    setState(() {
      _glowing[letter] = true;
      _score += 5;
    });

    if (_score >= _targetScore) {
      Future.delayed(const Duration(milliseconds: 1000), _completeGame);
    }
  }

  void _completeGame() {
    ref.read(audioServiceProvider).playWin();
    final stars = GameState.calculateStars(_score, _targetScore);
    ref.read(userProgressProvider.notifier).addGameResult('musical_abc', stars);
    if (mounted) {
      context.go('/rewards', extra: {'gameId': 'musical_abc', 'score': _score, 'stars': stars});
    }
  }

  @override
  Widget build(BuildContext context) {
    return GameShell(
      title: 'Musical Alphabet',
      themeColor: const Color(0xFFF59E0B),
      isPaused: false,
      onPauseToggle: () {},
      onRestart: _initGame,
      score: _score,
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Wrap(
            spacing: 15,
            runSpacing: 15,
            alignment: WrapAlignment.center,
            children: _alphabet.split('').map((letter) {
              final isGlowing = _glowing[letter] ?? false;
              
              // Map letter index to colors for a rainbow effect
              final colors = [
                Colors.red, Colors.orange, Colors.amber, 
                Colors.green, Colors.blue, Colors.indigo, Colors.purple
              ];
              final idx = _alphabet.indexOf(letter);
              final color = colors[idx % colors.length];

              return GestureDetector(
                onTap: () => _onLetterTap(letter),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: isGlowing ? Colors.white : color,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: isGlowing ? [
                      BoxShadow(color: color.withValues(alpha: 0.8), blurRadius: 20, spreadRadius: 5)
                    ] : [
                      BoxShadow(color: Colors.black26, offset: const Offset(0, 4), blurRadius: 4)
                    ],
                    border: Border.all(
                      color: isGlowing ? color : Colors.white, 
                      width: 4
                    ),
                  ),
                  child: Center(
                    child: Text(
                      letter,
                      style: TextStyle(
                        fontSize: 40,
                        fontWeight: FontWeight.bold,
                        color: isGlowing ? color : Colors.white,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}
