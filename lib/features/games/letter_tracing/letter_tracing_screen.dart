import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../shared/models/game_state.dart';
import '../../../shared/providers/providers.dart';
import '../../../shared/widgets/game_shell.dart';

class LetterTracingScreen extends ConsumerStatefulWidget {
  const LetterTracingScreen({super.key});

  @override
  ConsumerState<LetterTracingScreen> createState() => _LetterTracingScreenState();
}

class _LetterTracingScreenState extends ConsumerState<LetterTracingScreen> {
  final _random = Random();
  final String _alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZ";
  
  late String _targetLetter;
  
  int _score = 0;
  final int _targetScore = 50; 
  bool _isPaused = false;
  bool _successAnimation = false;

  List<Offset> _points = [];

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
    _points = [];
    _targetLetter = _alphabet[_random.nextInt(_alphabet.length)];
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(audioServiceProvider).playPhonetic(_targetLetter);
    });
  }

  void _checkTraceComplete() {
    if (_points.length > 50) { // Simple heuristic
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
    }
  }

  void _completeGame() {
    ref.read(audioServiceProvider).playWin();
    final stars = GameState.calculateStars(_score, _targetScore);
    ref.read(userProgressProvider.notifier).addGameResult('letter_tracing', stars);
    if (mounted) {
      context.go('/rewards', extra: {'gameId': 'letter_tracing', 'score': _score, 'stars': stars});
    }
  }

  @override
  Widget build(BuildContext context) {
    return GameShell(
      title: 'Letter Tracing',
      themeColor: const Color(0xFF10B981),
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
            AnimatedScale(
              scale: _successAnimation ? 1.2 : 1.0,
              duration: const Duration(milliseconds: 300),
              child: GestureDetector(
                onPanUpdate: (details) {
                  if (_isPaused || _successAnimation) return;
                  setState(() {
                    _points.add(details.localPosition);
                  });
                },
                onPanEnd: (details) {
                  if (_isPaused || _successAnimation) return;
                  _checkTraceComplete();
                },
                child: Container(
                  width: 300,
                  height: 400,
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
                    border: Border.all(color: const Color(0xFF10B981), width: 5),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(25),
                    child: Stack(
                      children: [
                        Center(
                          child: Text(
                            _targetLetter,
                            style: TextStyle(
                              fontSize: 250,
                              fontWeight: FontWeight.w100,
                              color: Colors.grey.shade200,
                            ),
                          ),
                        ),
                        CustomPaint(
                          painter: _DrawingPainter(_points),
                          size: const Size(300, 400),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 40),
            Text(
              'Trace the letter!',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade700,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _points = [];
                });
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF10B981),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              ),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                child: Text('Clear', style: TextStyle(fontSize: 20, color: Colors.white)),
              ),
            )
          ],
        ),
      ),
    );
  }
}

class _DrawingPainter extends CustomPainter {
  final List<Offset> points;
  _DrawingPainter(this.points);

  @override
  void paint(Canvas canvas, Size size) {
    Paint paint = Paint()
      ..color = const Color(0xFF10B981)
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 20.0;

    for (int i = 0; i < points.length - 1; i++) {
      if (points[i] != Offset.zero && points[i + 1] != Offset.zero) {
        canvas.drawLine(points[i], points[i + 1], paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
