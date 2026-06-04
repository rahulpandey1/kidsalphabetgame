import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/providers/providers.dart';
import '../../shared/widgets/bottom_nav.dart';

class BadgesScreen extends ConsumerWidget {
  const BadgesScreen({super.key});

  static const _badgeData = [
    _BadgeInfo(
      key: 'unicorn',
      emoji: '🦄',
      name: 'Unicorn Magic',
      subtitle: 'Earn 5 stars total',
      gradientColors: [Color(0xFFFF6FB7), Color(0xFFA855F7), Color(0xFF60A5FA)],
      condition: 'totalStars >= 5',
    ),
    _BadgeInfo(
      key: 'rainbow',
      emoji: '🌈',
      name: 'Rainbow Champion',
      subtitle: 'Play 3 different games',
      gradientColors: [Color(0xFFEF4444), Color(0xFFF59E0B), Color(0xFF22C55E), Color(0xFF3B82F6)],
      condition: 'gamesPlayed >= 3',
    ),
    _BadgeInfo(
      key: 'butterfly',
      emoji: '🦋',
      name: 'Butterfly Beauty',
      subtitle: 'Get 3 stars on any game',
      gradientColors: [Color(0xFF8B5CF6), Color(0xFFD946EF), Color(0xFFA78BFA)],
      condition: 'anyPerfect',
    ),
    _BadgeInfo(
      key: 'flowers',
      emoji: '🌸',
      name: 'Flower Friend',
      subtitle: 'Collect 10 stars',
      gradientColors: [Color(0xFFEC4899), Color(0xFFF472B6), Color(0xFFFDA4AF)],
      condition: 'totalStars >= 10',
    ),
    _BadgeInfo(
      key: 'rainbow_sky',
      emoji: '🌅',
      name: 'Rainbow Sky',
      subtitle: 'Play 5 games',
      gradientColors: [Color(0xFFF59E0B), Color(0xFFEC4899), Color(0xFF8B5CF6)],
      condition: 'gamesPlayed >= 5',
    ),
    _BadgeInfo(
      key: 'golden_star',
      emoji: '⭐',
      name: 'Golden Star',
      subtitle: 'Collect 20 stars',
      gradientColors: [Color(0xFFFBBF24), Color(0xFFF59E0B), Color(0xFFD97706)],
      condition: 'totalStars >= 20',
    ),
    _BadgeInfo(
      key: 'sticker_master',
      emoji: '🎨',
      name: 'Sticker Master',
      subtitle: 'Get stars in 5 games',
      gradientColors: [Color(0xFF22C55E), Color(0xFF3B82F6), Color(0xFFEC4899)],
      condition: 'gamesWithStars >= 5',
    ),
    _BadgeInfo(
      key: 'diamond_crown',
      emoji: '👑',
      name: 'Diamond Crown',
      subtitle: 'Earn 30 stars',
      gradientColors: [Color(0xFFFBBF24), Color(0xFFE5E7EB), Color(0xFFF9FAFB)],
      condition: 'totalStars >= 30',
    ),
    _BadgeInfo(
      key: 'champion',
      emoji: '🏆',
      name: 'Super Champion',
      subtitle: 'Play all 10 games',
      gradientColors: [Color(0xFFEF4444), Color(0xFFFBBF24), Color(0xFFDC2626)],
      condition: 'gamesPlayed >= 10',
    ),
    _BadgeInfo(
      key: 'first_star',
      emoji: '🌟',
      name: 'First Star!',
      subtitle: 'Earn your first star',
      gradientColors: [Color(0xFF4ADE80), Color(0xFF22C55E), Color(0xFF16A34A)],
      condition: 'totalStars >= 1',
    ),
  ];

  bool _isUnlocked(_BadgeInfo badge, dynamic progress) {
    final stars = progress.totalStars as int;
    final played = progress.gamesPlayed.length as int;
    final gamesWithStars = progress.gameHighScores.values.where((s) => (s as int) > 0).length;
    final hasAnyPerfect = progress.gameHighScores.values.any((s) => (s as int) == 3);

    switch (badge.key) {
      case 'unicorn': return stars >= 5;
      case 'rainbow': return played >= 3;
      case 'butterfly': return hasAnyPerfect;
      case 'flowers': return stars >= 10;
      case 'rainbow_sky': return played >= 5;
      case 'golden_star': return stars >= 20;
      case 'sticker_master': return gamesWithStars >= 5;
      case 'diamond_crown': return stars >= 30;
      case 'champion': return played >= 10;
      case 'first_star': return stars >= 1;
      default: return false;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(userProgressProvider);
    final unlocked = _badgeData.where((b) => _isUnlocked(b, progress)).toList();
    final locked = _badgeData.where((b) => !_isUnlocked(b, progress)).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFFFF0FB),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // Header
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                child: Column(
                  children: [
                    const Text(
                      '🏅 My Rewards',
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF1A1A2E),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${unlocked.length} / ${_badgeData.length} collected',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[500],
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Stars progress bar
                    _StarsProgressBar(totalStars: progress.totalStars),
                    const SizedBox(height: 20),

                    // Next prize card
                    _NextPrizeCard(
                      locked: locked,
                      totalStars: progress.totalStars,
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),

            // Unlocked section
            if (unlocked.isNotEmpty) ...[
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                  child: Row(
                    children: [
                      const Text('✨ Unlocked', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFF1A1A2E))),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${unlocked.length}',
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.primary),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.9,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, i) => _BadgeCard(badge: unlocked[i], unlocked: true),
                    childCount: unlocked.length,
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 24)),
            ],

            // Locked section
            if (locked.isNotEmpty) ...[
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                  child: Row(
                    children: [
                      const Text('🔒 Locked', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFF1A1A2E))),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${locked.length}',
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.grey[500]),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.9,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, i) => _BadgeCard(badge: locked[i], unlocked: false),
                    childCount: locked.length,
                  ),
                ),
              ),
            ],

            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        ),
      ),
      bottomNavigationBar: const BottomNavBar(currentIndex: 1),
    );
  }
}

// ─── Stars Progress Bar ───────────────────────────────────────────────────────

class _StarsProgressBar extends StatelessWidget {
  final int totalStars;
  const _StarsProgressBar({required this.totalStars});

  @override
  Widget build(BuildContext context) {
    final milestones = [1, 5, 10, 20, 30];
    final next = milestones.firstWhere((m) => m > totalStars, orElse: () => 30);
    final prev = milestones.lastWhere((m) => m <= totalStars, orElse: () => 0);
    final progress = next == prev ? 1.0 : (totalStars - prev) / (next - prev);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF667EEA).withValues(alpha: 0.4),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text('⭐', style: TextStyle(fontSize: 20)),
              const SizedBox(width: 8),
              Text(
                '$totalStars Stars Collected',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white),
              ),
              const Spacer(),
              Text(
                'Next: $next ⭐',
                style: const TextStyle(fontSize: 12, color: Colors.white70, fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress.clamp(0.0, 1.0),
              minHeight: 10,
              backgroundColor: Colors.white.withValues(alpha: 0.25),
              valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFFBBF24)),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Next Prize Card ──────────────────────────────────────────────────────────

class _NextPrizeCard extends StatelessWidget {
  final List<_BadgeInfo> locked;
  final int totalStars;
  const _NextPrizeCard({required this.locked, required this.totalStars});

  @override
  Widget build(BuildContext context) {
    if (locked.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [Color(0xFFFBBF24), Color(0xFFF59E0B)]),
          borderRadius: BorderRadius.circular(24),
        ),
        child: const Row(
          children: [
            Text('🏆', style: TextStyle(fontSize: 36)),
            SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('All Rewards Unlocked!', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Colors.white)),
                  Text('You are a CHAMPION! 🎉', style: TextStyle(fontSize: 13, color: Colors.white70)),
                ],
              ),
            ),
          ],
        ),
      );
    }

    final next = locked.first;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: next.gradientColors.sublist(0, 2)),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Center(
              child: Text(next.emoji, style: const TextStyle(fontSize: 28)),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Next Reward', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.grey[500])),
                Text(next.name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: Color(0xFF1A1A2E))),
                Text(next.subtitle, style: TextStyle(fontSize: 12, color: Colors.grey[400])),
              ],
            ),
          ),
          const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
        ],
      ),
    );
  }
}

// ─── Badge Card ───────────────────────────────────────────────────────────────

class _BadgeCard extends StatefulWidget {
  final _BadgeInfo badge;
  final bool unlocked;
  const _BadgeCard({required this.badge, required this.unlocked});

  @override
  State<_BadgeCard> createState() => _BadgeCardState();
}

class _BadgeCardState extends State<_BadgeCard> with SingleTickerProviderStateMixin {
  late AnimationController _shimmerController;
  late Animation<double> _shimmerAnim;

  @override
  void initState() {
    super.initState();
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
    _shimmerAnim = Tween<double>(begin: -1.5, end: 1.5).animate(
      CurvedAnimation(parent: _shimmerController, curve: Curves.easeInOut),
    );
    if (widget.unlocked) {
      _shimmerController.repeat();
    }
  }

  @override
  void dispose() {
    _shimmerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _shimmerAnim,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: widget.unlocked
                ? LinearGradient(
                    colors: widget.badge.gradientColors,
                    begin: Alignment(_shimmerAnim.value - 1, -0.5),
                    end: Alignment(_shimmerAnim.value + 1, 0.5),
                  )
                : null,
            color: widget.unlocked ? null : Colors.grey[100],
            boxShadow: widget.unlocked
                ? [
                    BoxShadow(
                      color: widget.badge.gradientColors.first.withValues(alpha: 0.4),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ]
                : [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
          ),
          child: child,
        );
      },
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Emoji / Icon area
            Stack(
              alignment: Alignment.topRight,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: widget.unlocked
                        ? Colors.white.withValues(alpha: 0.25)
                        : Colors.grey[200],
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: widget.unlocked
                        ? Text(
                            widget.badge.emoji,
                            style: const TextStyle(fontSize: 32),
                          )
                        : Text(
                            widget.badge.emoji,
                            style: TextStyle(
                              fontSize: 32,
                              color: Colors.grey[300], // greyed out
                            ),
                          ),
                  ),
                ),
                if (widget.unlocked)
                  Container(
                    width: 22,
                    height: 22,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: const Center(
                      child: Text('✓', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: Color(0xFF22C55E))),
                    ),
                  )
                else
                  Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.lock, size: 12, color: Colors.white),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            // Name
            Text(
              widget.badge.name,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: widget.unlocked ? Colors.white : Colors.grey[500],
                height: 1.2,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            // Subtitle
            Text(
              widget.unlocked ? '✨ Collected!' : widget.badge.subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11,
                color: widget.unlocked ? Colors.white.withValues(alpha: 0.85) : Colors.grey[400],
                fontWeight: FontWeight.w500,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Data ─────────────────────────────────────────────────────────────────────

class _BadgeInfo {
  final String key;
  final String emoji;
  final String name;
  final String subtitle;
  final List<Color> gradientColors;
  final String condition;

  const _BadgeInfo({
    required this.key,
    required this.emoji,
    required this.name,
    required this.subtitle,
    required this.gradientColors,
    required this.condition,
  });
}
