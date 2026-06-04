import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../shared/models/game_state.dart';
import '../../../shared/providers/providers.dart';
import '../../../shared/widgets/game_shell.dart';

class WordBuilderScreen extends ConsumerStatefulWidget {
  const WordBuilderScreen({super.key});

  @override
  ConsumerState<WordBuilderScreen> createState() => _WordBuilderScreenState();
}

class _WordBuilderScreenState extends ConsumerState<WordBuilderScreen> {
  final _random = Random();
  final String _alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZ";
  final List<String> _words = ["CAT", "DOG", "SUN", "HAT", "PIG", "COW", "BOX"];
  
  late String _targetWord;
  late int _missingIndex;
  late String _targetLetter;
  late List<String> _options;
  
  int _score = 0;
  final int _targetScore = 100; 
  bool _isPaused = false;
  String? _wrongChoice;
  bool _successAnimation = false;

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
    _successAnimation = false;
    _wrongChoice = null;
    
    _targetWord = _words[_random.nextInt(_words.length)];
    _missingIndex = _random.nextInt(_targetWord.length);
    _targetLetter = _targetWord[_missingIndex];
    
    final Set<String> opts = {_targetLetter};
    while(opts.length < 4) {
      opts.add(_alphabet[_random.nextInt(_alphabet.length)]);
    }
    _options = opts.toList()..shuffle();
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(audioServiceProvider).playPhonetic(_targetLetter);
    });
  }

  void _onOptionTap(String selected) {
    if (_isPaused || _successAnimation) return;

    if (selected == _targetLetter) {
      ref.read(audioServiceProvider).playCorrect();
      setState(() {
        _successAnimation = true;
        _score += 20;
      });
      
      if (_score >= _targetScore) {
        Future.delayed(const Duration(milliseconds: 1000), _completeGame);
      } else {
        Future.delayed(const Duration(milliseconds: 1500), () {
          if (mounted) setState(() => _nextRound());
        });
      }
    } else {
      ref.read(audioServiceProvider).playWrong();
      setState(() {
        _wrongChoice = selected;
      });
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) setState(() => _wrongChoice = null);
      });
    }
  }

  void _completeGame() {
    ref.read(audioServiceProvider).playWin();
    final stars = GameState.calculateStars(_score, _targetScore);
    ref.read(userProgressProvider.notifier).addGameResult('word_builder', stars);
    if (mounted) {
      context.go('/rewards', extra: {'gameId': 'word_builder', 'score': _score, 'stars': stars});
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = [Colors.purple, Colors.teal, Colors.indigo, Colors.amber];

    return GameShell(
      title: 'Word Builder',
      themeColor: const Color(0xFF8B5CF6),
      isPaused: _isPaused,
      onPauseToggle: () {
        setState(() => _isPaused = !_isPaused);
      },
      onRestart: () => setState(() => _initGame()),
      score: _score,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(_targetWord.length, (index) {
                final isMissing = index == _missingIndex;
                final displayLetter = isMissing && !_successAnimation ? '_' : _targetWord[index];
                
                return AnimatedScale(
                  scale: isMissing && _successAnimation ? 1.2 : 1.0,
                  duration: const Duration(milliseconds: 300),
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 10),
                    width: 100,
                    height: 120,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        )
                      ],
                      border: Border.all(
                        color: isMissing ? const Color(0xFF8B5CF6) : Colors.grey.shade300, 
                        width: isMissing ? 5 : 2
                      ),
                    ),
                    child: Center(
                      child: Text(
                        displayLetter,
                        style: TextStyle(
                          fontSize: 60,
                          fontWeight: FontWeight.bold,
                          color: isMissing ? const Color(0xFF8B5CF6) : Colors.black87,
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 60),
            Wrap(
              spacing: 20,
              runSpacing: 20,
              alignment: WrapAlignment.center,
              children: _options.asMap().entries.map((entry) {
                final idx = entry.key;
                final letter = entry.value;
                final isWrong = _wrongChoice == letter;
                final isCorrectAndWon = _successAnimation && letter == _targetLetter;
                final color = colors[idx % colors.length];

                return GestureDetector(
                  onTap: () => _onOptionTap(letter),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    transform: isWrong 
                        ? Matrix4.translationValues(10.0, 0.0, 0.0) 
                        : (isCorrectAndWon ? Matrix4.diagonal3Values(1.1, 1.1, 1.0) : Matrix4.identity()),
                    width: 90,
                    height: 90,
                    decoration: BoxDecoration(
                      color: isWrong ? Colors.grey : color,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: color.withValues(alpha: 0.5),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                      border: Border.all(color: Colors.white, width: 3),
                    ),
                    child: Center(
                      child: Text(
                        letter,
                        style: const TextStyle(
                          fontSize: 45,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}
