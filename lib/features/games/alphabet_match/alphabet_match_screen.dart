import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../shared/models/game_state.dart';
import '../../../shared/providers/providers.dart';
import '../../../shared/widgets/game_shell.dart';

class AlphabetMatchScreen extends ConsumerStatefulWidget {
  const AlphabetMatchScreen({super.key});

  @override
  ConsumerState<AlphabetMatchScreen> createState() => _AlphabetMatchScreenState();
}

class _AlphabetMatchScreenState extends ConsumerState<AlphabetMatchScreen> {
  final _random = Random();
  final String _alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZ";
  
  late String _targetLetter;
  late List<String> _options;
  int _score = 0;
  final int _targetScore = 100; // 10 successful matches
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
    
    _targetLetter = _alphabet[_random.nextInt(_alphabet.length)];
    
    // Pick 3 random wrong options
    final Set<String> opts = {_targetLetter};
    while(opts.length < 4) {
      opts.add(_alphabet[_random.nextInt(_alphabet.length)]);
    }
    _options = opts.toList()..shuffle();
    
    // Play the target sound initially
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(audioServiceProvider).playPhonetic(_targetLetter);
    });
  }

  void _onOptionTap(String selected) {
    if (_isPaused || _successAnimation) return;

    if (selected == _targetLetter) {
      // Correct
      ref.read(audioServiceProvider).playCorrect();
      setState(() {
        _successAnimation = true;
        _score += 10;
      });
      
      if (_score >= _targetScore) {
        Future.delayed(const Duration(milliseconds: 1000), _completeGame);
      } else {
        Future.delayed(const Duration(milliseconds: 1500), () {
          if (mounted) setState(() => _nextRound());
        });
      }
    } else {
      // Wrong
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
    ref.read(userProgressProvider.notifier).addGameResult('alphabet_match', stars);
    if (mounted) {
      context.go('/rewards', extra: {'gameId': 'alphabet_match', 'score': _score, 'stars': stars});
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = [Colors.pink, Colors.blue, Colors.green, Colors.orange];

    return GameShell(
      title: 'Alphabet Match',
      themeColor: const Color(0xFFEC4899),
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
            // Target Letter
            GestureDetector(
              onTap: () => ref.read(audioServiceProvider).playPhonetic(_targetLetter),
              child: AnimatedScale(
                scale: _successAnimation ? 1.2 : 1.0,
                duration: const Duration(milliseconds: 300),
                child: Container(
                  width: 150,
                  height: 150,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      )
                    ],
                    border: Border.all(color: const Color(0xFFEC4899), width: 5),
                  ),
                  child: Center(
                    child: Text(
                      _targetLetter,
                      style: const TextStyle(
                        fontSize: 80,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFEC4899),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 50),
            
            // Options Grid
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
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      color: isWrong ? Colors.grey : color,
                      shape: BoxShape.circle,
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
                          fontSize: 50,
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
