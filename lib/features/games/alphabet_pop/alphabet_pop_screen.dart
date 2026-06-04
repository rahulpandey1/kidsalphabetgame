import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../shared/models/game_state.dart';
import '../../../shared/providers/providers.dart';
import '../../../shared/widgets/game_shell.dart';

class AlphabetPopScreen extends ConsumerStatefulWidget {
  const AlphabetPopScreen({super.key});
  @override
  ConsumerState<AlphabetPopScreen> createState() => _AlphabetPopScreenState();
}

class _AlphabetPopScreenState extends ConsumerState<AlphabetPopScreen> with SingleTickerProviderStateMixin {
  final _random = Random();
  final List<_LetterBubble> _bubbles = [];
  int _score = 0;
  bool _isPaused = false;
  Timer? _spawnTimer;
  late final Ticker _ticker;
  final int _targetScore = 150; // Pop 30 letters to "win"

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((_) {
      if (!_isPaused && mounted) _moveBubbles();
    });
    _initGame();
  }

  void _initGame() {
    _bubbles.clear();
    _score = 0;
    _startTimers();
  }

  void _startTimers() {
    _spawnTimer?.cancel();
    _spawnTimer = Timer.periodic(const Duration(milliseconds: 1200), (_) {
      if (!_isPaused && mounted) _spawnBubble();
    });
    if (!_ticker.isTicking) _ticker.start();
  }

  void _spawnBubble() {
    if (_bubbles.length > 8) return;
    final colors = [Colors.red, Colors.blue, Colors.green, Colors.yellow, Colors.purple, Colors.orange, Colors.pink];
    final letters = "ABCDEFGHIJKLMNOPQRSTUVWXYZ";
    final letter = letters[_random.nextInt(letters.length)];
    setState(() {
      _bubbles.add(_LetterBubble(
        letter: letter,
        x: _random.nextDouble() * 0.8 + 0.1,
        y: 1.1,
        color: colors[_random.nextInt(colors.length)],
        speed: 0.002 + _random.nextDouble() * 0.002, // Slow floating
        size: 80.0 + _random.nextDouble() * 40,
      ));
    });
  }

  void _moveBubbles() {
    setState(() {
      for (var b in _bubbles) {
        b.y -= b.speed;
      }
      // Re-spawn bubbles that go off top without penalty
      _bubbles.removeWhere((b) => b.y < -0.2 || b.popped);
      if (_score >= _targetScore) _completeGame();
    });
  }

  void _popBubble(int idx) {
    if (_bubbles[idx].popped) return;
    
    final letter = _bubbles[idx].letter;
    ref.read(audioServiceProvider).playPhonetic(letter);
    ref.read(audioServiceProvider).playBoing(); // Particle effect sound
    
    setState(() {
      _bubbles[idx].popped = true;
      _score += 5;
    });
  }

  void _completeGame() {
    _spawnTimer?.cancel();
    _ticker.stop();
    ref.read(audioServiceProvider).playWin();
    final stars = GameState.calculateStars(_score, _targetScore);
    ref.read(userProgressProvider.notifier).addGameResult('alphabet_pop', stars);
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) context.go('/rewards', extra: {'gameId': 'alphabet_pop', 'score': _score, 'stars': stars});
    });
  }

  @override
  void dispose() {
    _spawnTimer?.cancel();
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GameShell(
      title: 'Alphabet Pop',
      themeColor: const Color(0xFF3B82F6),
      isPaused: _isPaused,
      onPauseToggle: () {
        setState(() => _isPaused = !_isPaused);
        if (!_isPaused) {
          _startTimers();
        } else { _spawnTimer?.cancel(); _ticker.stop(); }
      },
      onRestart: () => setState(() => _initGame()),
      score: _score,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return Stack(
            children: [
              ..._bubbles.asMap().entries.map((entry) {
                final i = entry.key;
                final b = entry.value;
                return Positioned(
                  left: b.x * constraints.maxWidth - b.size / 2,
                  top: b.y * constraints.maxHeight - b.size / 2,
                  child: RepaintBoundary(
                    child: GestureDetector(
                      onTap: () => _popBubble(i),
                      child: AnimatedScale(
                        scale: b.popped ? 0.0 : 1.0,
                        duration: const Duration(milliseconds: 200),
                        curve: Curves.easeInBack,
                        child: Container(
                          width: b.size,
                          height: b.size,
                          decoration: BoxDecoration(
                            color: b.color,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 4),
                            boxShadow: [
                              BoxShadow(color: b.color.withValues(alpha: 0.5), blurRadius: 10, offset: const Offset(0, 5)),
                              const BoxShadow(color: Colors.white30, offset: Offset(0, 4), blurRadius: 4, blurStyle: BlurStyle.inner)
                            ],
                          ),
                          child: Center(
                            child: Text(
                              b.letter,
                              style: TextStyle(
                                fontSize: b.size * 0.5,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ],
          );
        },
      ),
    );
  }
}

class _LetterBubble {
  final String letter;
  double x, y;
  final Color color;
  final double speed;
  final double size;
  bool popped = false;
  _LetterBubble({required this.letter, required this.x, required this.y, required this.color, required this.speed, required this.size});
}
