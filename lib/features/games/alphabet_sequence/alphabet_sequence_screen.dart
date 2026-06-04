import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../shared/models/game_state.dart';
import '../../../shared/providers/providers.dart';
import '../../../shared/widgets/game_shell.dart';

class AlphabetSequenceScreen extends ConsumerStatefulWidget {
  const AlphabetSequenceScreen({super.key});

  @override
  ConsumerState<AlphabetSequenceScreen> createState() => _AlphabetSequenceScreenState();
}

class _AlphabetSequenceScreenState extends ConsumerState<AlphabetSequenceScreen> {
  final _random = Random();
  final String _alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZ";
  
  late int _startIndex;
  late int _missingOffset;
  late String _targetLetter;
  late List<String> _options;
  
  int _score = 0;
  final int _targetScore = 100; // 10 sequences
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
    
    // Choose a random starting letter index from A to U (so we can show 4 letters)
    _startIndex = _random.nextInt(_alphabet.length - 4);
    _missingOffset = _random.nextInt(4); // 0, 1, 2, or 3 will be missing
    
    _targetLetter = _alphabet[_startIndex + _missingOffset];
    
    final Set<String> opts = {_targetLetter};
    while(opts.length < 4) {
      opts.add(_alphabet[_random.nextInt(_alphabet.length)]);
    }
    _options = opts.toList()..shuffle();
    
    // Optionally play a sound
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
    ref.read(userProgressProvider.notifier).addGameResult('alphabet_sequence', stars);
    if (mounted) {
      context.go('/rewards', extra: {'gameId': 'alphabet_sequence', 'score': _score, 'stars': stars});
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = [Colors.redAccent, Colors.greenAccent, Colors.blueAccent, Colors.orangeAccent];

    return GameShell(
      title: 'Alphabet Sequence',
      themeColor: const Color(0xFFEF4444),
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
              children: List.generate(4, (index) {
                final isMissing = index == _missingOffset;
                final displayLetter = isMissing && !_successAnimation 
                    ? '?' 
                    : _alphabet[_startIndex + index];
                
                return AnimatedScale(
                  scale: isMissing && _successAnimation ? 1.2 : 1.0,
                  duration: const Duration(milliseconds: 300),
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 8),
                    width: 70,
                    height: 90,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        )
                      ],
                      border: Border.all(
                        color: isMissing ? const Color(0xFFEF4444) : Colors.grey.shade300, 
                        width: isMissing ? 4 : 2
                      ),
                    ),
                    child: Center(
                      child: Text(
                        displayLetter,
                        style: TextStyle(
                          fontSize: 45,
                          fontWeight: FontWeight.bold,
                          color: isMissing ? const Color(0xFFEF4444) : Colors.black87,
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
                    width: 80,
                    height: 80,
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
                          fontSize: 40,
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
