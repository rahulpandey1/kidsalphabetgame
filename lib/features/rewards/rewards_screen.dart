import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:confetti/confetti.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/game_data.dart';

class RewardsScreen extends ConsumerStatefulWidget {
  final Map<String, dynamic>? extras;
  const RewardsScreen({super.key, this.extras});

  @override
  ConsumerState<RewardsScreen> createState() => _RewardsScreenState();
}

class _RewardsScreenState extends ConsumerState<RewardsScreen>
    with TickerProviderStateMixin {
  late ConfettiController _confettiController;
  late AnimationController _floatController;
  late AnimationController _trophyController;
  late AnimationController _starBounceController;
  late Animation<double> _trophyScale;
  late Animation<double> _starBounce;

  final List<_FloatingEmoji> _floatingEmojis = [];
  final _rand = Random();

  static const _emojis = ['⭐', '💖', '🌸', '🦋', '🌈', '✨', '🌟', '🎀'];

  @override
  void initState() {
    super.initState();

    // Confetti — more particles, longer
    _confettiController = ConfettiController(duration: const Duration(seconds: 5));
    _confettiController.play();

    // Trophy zoom-in
    _trophyController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _trophyScale = CurvedAnimation(parent: _trophyController, curve: Curves.elasticOut);
    _trophyController.forward();

    // Stars bounce
    _starBounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _starBounce = CurvedAnimation(parent: _starBounceController, curve: Curves.bounceOut);
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) _starBounceController.forward();
    });

    // Floating emoji spawner
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();

    // Pre-spawn a bunch of floaters
    for (int i = 0; i < 12; i++) {
      _floatingEmojis.add(_FloatingEmoji(
        emoji: _emojis[_rand.nextInt(_emojis.length)],
        x: _rand.nextDouble(),
        startY: 1.0 + _rand.nextDouble() * 0.5,
        speed: 0.3 + _rand.nextDouble() * 0.4,
        size: 16 + _rand.nextDouble() * 20,
        delay: _rand.nextDouble(),
      ));
    }
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _trophyController.dispose();
    _starBounceController.dispose();
    _floatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final score = widget.extras?['score'] as int? ?? 0;
    final stars = widget.extras?['stars'] as int? ?? 0;
    final isPerfect = stars == 3;

    return Scaffold(
      body: Stack(
        children: [
          // Animated gradient background
          Positioned.fill(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 800),
              decoration: BoxDecoration(
                gradient: isPerfect
                    ? const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Color(0xFFFF6FB7),
                          Color(0xFFA855F7),
                          Color(0xFF60A5FA),
                          Color(0xFF4ADE80),
                        ],
                      )
                    : const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFFF0F9FF), Color(0xFFFFF0FB)],
                      ),
              ),
            ),
          ),

          // Floating emojis
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _floatController,
              builder: (context, _) {
                return CustomPaint(
                  painter: _FloatingEmojiPainter(
                    emojis: _floatingEmojis,
                    progress: _floatController.value,
                  ),
                );
              },
            ),
          ),

          // Dot pattern overlay (subtle)
          Positioned.fill(
            child: CustomPaint(painter: _DotPatternPainter()),
          ),

          SafeArea(
            child: Column(
              children: [
                // Top bar
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => context.go('/home'),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.4),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.close, size: 22, color: Colors.white),
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.4),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          isPerfect ? '🌟 Perfect! 🌟' : 'Level Complete!',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: isPerfect ? Colors.white : const Color(0xFF1A1A2E),
                          ),
                        ),
                      ),
                      const Spacer(),
                      const SizedBox(width: 40),
                    ],
                  ),
                ),

                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.only(bottom: 24),
                    child: Column(
                      children: [
                        const SizedBox(height: 8),

                        // Trophy card
                        ScaleTransition(
                          scale: _trophyScale,
                          child: _TrophyCard(stars: stars, isPerfect: isPerfect),
                        ),

                        const SizedBox(height: 16),

                        // Stars row (bounce in)
                        ScaleTransition(
                          scale: _starBounce,
                          child: _StarsRow(stars: stars, isPerfect: isPerfect),
                        ),

                        const SizedBox(height: 16),

                        // Perfect score reward unlock banner
                        if (isPerfect) _RewardUnlockBanner(),

                        const SizedBox(height: 16),

                        // Score card
                        _ScoreCard(score: score, isPerfect: isPerfect),

                        const SizedBox(height: 28),

                        // Action buttons
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 32),
                          child: Column(children: [
                            _ActionButton(
                              label: 'Next Game',
                              icon: Icons.play_arrow,
                              isPrimary: true,
                              isPerfect: isPerfect,
                              onTap: () => context.go('/home'),
                            ),
                            const SizedBox(height: 12),
                            _ActionButton(
                              label: 'Play Again',
                              icon: Icons.refresh,
                              isPrimary: false,
                              isPerfect: isPerfect,
                              onTap: () {
                                final gameId = widget.extras?['gameId'] as String?;
                                context.go(gameId != null ? '/game/$gameId' : '/home');
                              },
                            ),
                          ]),
                        ),

                        const SizedBox(height: 24),

                        // More Adventures
                        Padding(
                          padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              '🎮 More Adventures',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: isPerfect ? Colors.white : Colors.grey[700],
                              ),
                            ),
                          ),
                        ),
                        SizedBox(
                          height: 90,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            separatorBuilder: (_, __) => const SizedBox(width: 12),
                            itemCount: allGames.length.clamp(0, 5),
                            itemBuilder: (_, i) {
                              final g = allGames[i];
                              return Container(
                                width: 80,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: isPerfect ? 0.3 : 1.0),
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: [
                                    BoxShadow(
                                      color: g.color.withValues(alpha: 0.2),
                                      blurRadius: 8,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(g.icon, size: 32, color: g.color),
                                    const SizedBox(height: 4),
                                    Text(
                                      g.name.split(' ').first,
                                      style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w600),
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Confetti — rainbow colors, full blast
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              shouldLoop: false,
              numberOfParticles: 50,
              gravity: 0.2,
              emissionFrequency: 0.08,
              colors: const [
                Color(0xFFFF6FB7), Color(0xFFFBBF24), Color(0xFF4ADE80),
                Color(0xFF60A5FA), Color(0xFFA855F7), Color(0xFFEF4444),
                Color(0xFFEC4899), Color(0xFF22D3EE), Color(0xFFFCD34D),
              ],
            ),
          ),

          // Side confetti
          Align(
            alignment: Alignment.topLeft,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirection: pi / 4,
              numberOfParticles: 20,
              gravity: 0.3,
              colors: const [Color(0xFFFF6FB7), Color(0xFFFBBF24), Color(0xFF4ADE80)],
            ),
          ),
          Align(
            alignment: Alignment.topRight,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirection: 3 * pi / 4,
              numberOfParticles: 20,
              gravity: 0.3,
              colors: const [Color(0xFF60A5FA), Color(0xFFA855F7), Color(0xFFEC4899)],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Trophy Card ──────────────────────────────────────────────────────────────

class _TrophyCard extends StatelessWidget {
  final int stars;
  final bool isPerfect;
  const _TrophyCard({required this.stars, required this.isPerfect});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 32),
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
      decoration: BoxDecoration(
        gradient: isPerfect
            ? const LinearGradient(
                colors: [Color(0xFFFBBF24), Color(0xFFF59E0B), Color(0xFFD97706)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : LinearGradient(
                colors: [Colors.white, Colors.grey.shade50],
              ),
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: (isPerfect ? const Color(0xFFFBBF24) : Colors.grey).withValues(alpha: 0.4),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          // Trophy emoji
          Text(
            stars == 3 ? '🏆' : stars == 2 ? '🥈' : '🥉',
            style: const TextStyle(fontSize: 72),
          ),
          if (isPerfect) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                '✨ AMAZING! ✨',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  letterSpacing: 1.5,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ─── Stars Row ────────────────────────────────────────────────────────────────

class _StarsRow extends StatelessWidget {
  final int stars;
  final bool isPerfect;
  const _StarsRow({required this.stars, required this.isPerfect});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(3, (i) {
        final earned = i < stars;
        final isCenter = i == 1;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: Text(
            earned ? '⭐' : '☆',
            style: TextStyle(
              fontSize: isCenter ? 52 : 40,
              color: earned ? null : Colors.grey[300],
            ),
          ),
        );
      }),
    );
  }
}

// ─── Reward Unlock Banner ─────────────────────────────────────────────────────

class _RewardUnlockBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 32),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.5), width: 1.5),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('🦄', style: TextStyle(fontSize: 28)),
          const SizedBox(width: 12),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '🎉 Reward Unlocked!',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Colors.white),
              ),
              Text(
                'Check your Rewards collection!',
                style: TextStyle(fontSize: 12, color: Colors.white70, fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── Score Card ───────────────────────────────────────────────────────────────

class _ScoreCard extends StatelessWidget {
  final int score;
  final bool isPerfect;
  const _ScoreCard({required this.score, required this.isPerfect});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 32),
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 18),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: isPerfect ? 0.35 : 1.0),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            '$score',
            style: TextStyle(
              fontSize: 44,
              fontWeight: FontWeight.w900,
              color: isPerfect ? Colors.white : AppColors.primaryDark,
            ),
          ),
          Text(
            'POINTS EARNED',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: isPerfect ? Colors.white70 : Colors.grey[500],
              letterSpacing: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Action Button ────────────────────────────────────────────────────────────

class _ActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isPrimary;
  final bool isPerfect;
  final VoidCallback onTap;

  const _ActionButton({
    required this.label,
    required this.icon,
    required this.isPrimary,
    required this.isPerfect,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          gradient: isPrimary
              ? const LinearGradient(
                  colors: [Color(0xFF4ADE80), Color(0xFF22C55E)],
                )
              : null,
          color: isPrimary ? null : Colors.white.withValues(alpha: isPerfect ? 0.3 : 1.0),
          borderRadius: BorderRadius.circular(50),
          boxShadow: isPrimary
              ? [
                  BoxShadow(
                    color: const Color(0xFF22C55E).withValues(alpha: 0.4),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: isPrimary ? Colors.white : (isPerfect ? Colors.white : Colors.grey[700]),
              size: 22,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: isPrimary ? Colors.white : (isPerfect ? Colors.white : Colors.grey[700]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Floating Emoji Painter ───────────────────────────────────────────────────

class _FloatingEmoji {
  final String emoji;
  final double x;
  final double startY;
  final double speed;
  final double size;
  final double delay;
  const _FloatingEmoji({
    required this.emoji, required this.x, required this.startY,
    required this.speed, required this.size, required this.delay,
  });
}

class _FloatingEmojiPainter extends CustomPainter {
  final List<_FloatingEmoji> emojis;
  final double progress;

  const _FloatingEmojiPainter({required this.emojis, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final tp = TextPainter(textDirection: TextDirection.ltr);
    for (final e in emojis) {
      final t = ((progress + e.delay) % 1.0);
      final yFraction = e.startY - t * (e.startY + 0.2) * e.speed;
      if (yFraction < -0.1 || yFraction > 1.1) continue;
      final x = e.x * size.width;
      final y = yFraction * size.height;
      final opacity = (yFraction < 0.1 ? yFraction * 10 : (yFraction > 0.9 ? (1 - yFraction) * 10 : 1.0)).clamp(0.0, 1.0);
      tp.text = TextSpan(
        text: e.emoji,
        style: TextStyle(fontSize: e.size, color: Colors.white.withValues(alpha: opacity * 0.5)),
      );
      tp.layout();
      tp.paint(canvas, Offset(x, y));
    }
  }

  @override
  bool shouldRepaint(_FloatingEmojiPainter old) => old.progress != progress;
}

// ─── Dot Pattern ─────────────────────────────────────────────────────────────

class _DotPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.06)
      ..style = PaintingStyle.fill;
    const spacing = 28.0;
    for (double x = 0; x < size.width; x += spacing) {
      for (double y = 0; y < size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), 2, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
