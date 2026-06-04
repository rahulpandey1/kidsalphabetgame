import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';

class GameShell extends StatefulWidget {
  final String title;
  final Color themeColor;
  final Widget child;
  final VoidCallback? onHint;
  final VoidCallback onRestart;
  final VoidCallback? onCheck;
  final int currentLevel;
  final int totalLevels;
  final bool isPaused;
  final VoidCallback onPauseToggle;
  final int score;

  const GameShell({
    super.key,
    required this.title,
    required this.themeColor,
    required this.child,
    this.onHint,
    required this.onRestart,
    this.onCheck,
    this.currentLevel = 1,
    this.totalLevels = 3,
    this.isPaused = false,
    required this.onPauseToggle,
    this.score = 0,
  });

  @override
  State<GameShell> createState() => _GameShellState();
}

class _GameShellState extends State<GameShell> {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor =
        isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      body: Stack(
        children: [
          // Background blobs
          Positioned(
            top: 80,
            left: -40,
            child: _BackgroundBlob(color: widget.themeColor, size: 128, alpha: 0.1),
          ),
          const Positioned(
            bottom: 80,
            right: -40,
            child: _BackgroundBlob(color: Colors.blue, size: 160, alpha: 0.08),
          ),
          SafeArea(
            child: Column(
              children: [
                // Top Bar
                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16.0, vertical: 12.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildCircleButton(
                        Icons.arrow_back,
                        isDark,
                        () => context.go('/home'),
                      ),
                      Expanded(
                        child: Column(
                          children: [
                            Text(
                              widget.title,
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: textColor,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: List.generate(
                                widget.totalLevels,
                                (i) => Padding(
                                  padding:
                                      const EdgeInsets.symmetric(horizontal: 2),
                                  child: Container(
                                    width: 8,
                                    height: 8,
                                    decoration: BoxDecoration(
                                      color: i < widget.currentLevel
                                          ? AppColors.primary
                                          : AppColors.primary.withValues(alpha: 0.3),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      _buildCircleButton(
                        widget.isPaused ? Icons.play_arrow : Icons.pause,
                        isDark,
                        widget.onPauseToggle,
                        highlight: true,
                      ),
                    ],
                  ),
                ),
                // Score display
                if (widget.score > 0)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.star,
                              color: Colors.amber, size: 18),
                          const SizedBox(width: 4),
                          Text(
                            '${widget.score}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                // Game content
                Expanded(
                  child: widget.isPaused
                      ? _buildPauseOverlay(isDark, textColor)
                      : widget.child,
                ),
                // Bottom action bar
                _buildBottomBar(isDark),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _handleHint() {
    if (widget.onHint != null) {
      widget.onHint!();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            'No hints available for this game!',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white, fontSize: 13),
          ),
          backgroundColor: Colors.black87,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(milliseconds: 1500),
          width: 220,
          elevation: 0,
          shape: const StadiumBorder(),
        ),
      );
    }
  }

  Widget _buildPauseOverlay(bool isDark, Color textColor) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.pause_circle_filled,
              size: 80, color: AppColors.primary.withValues(alpha: 0.5)),
          const SizedBox(height: 16),
          Text(
            'Game Paused',
            style: TextStyle(
                fontSize: 24, fontWeight: FontWeight.bold, color: textColor),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: widget.onPauseToggle,
            icon: const Icon(Icons.play_arrow),
            label: const Text('Resume'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.black87,
              padding:
                  const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar(bool isDark) {
    return Container(
      padding: const EdgeInsets.only(left: 24, right: 24, top: 12, bottom: 16),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.backgroundDark.withValues(alpha: 0.5)
            : Colors.white,
        border: Border(
          top: BorderSide(
              color: isDark ? AppColors.borderDark : AppColors.borderLight),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildActionButton(
              Icons.lightbulb, 'Hint', Colors.amber, _handleHint),
          // Center check button
          if (widget.onCheck != null)
            Transform.translate(
              offset: const Offset(0, -16),
              child: GestureDetector(
                onTap: widget.onCheck,
                child: Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                    border: Border.all(
                        color: isDark
                            ? AppColors.backgroundDark
                            : Colors.white,
                        width: 5),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.3),
                        blurRadius: 16,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child:
                      const Icon(Icons.check, size: 36, color: Colors.black),
                ),
              ),
            ),
          _buildActionButton(
              Icons.refresh, 'Restart', Colors.red, widget.onRestart),
        ],
      ),
    );
  }

  Widget _buildCircleButton(
      IconData icon, bool isDark, VoidCallback onTap,
      {bool highlight = false}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: highlight
              ? (isDark
                  ? Colors.orange.withValues(alpha: 0.15)
                  : Colors.orange[50])
              : (isDark ? Colors.white.withValues(alpha: 0.1) : Colors.white),
          shape: BoxShape.circle,
          border: Border.all(
              color:
                  isDark ? AppColors.cardBorderDark : AppColors.borderLight),
        ),
        child: Icon(
          icon,
          color: highlight
              ? Colors.orange
              : (isDark ? Colors.white70 : Colors.black54),
          size: 22,
        ),
      ),
    );
  }

  Widget _buildActionButton(
      IconData icon, String label, MaterialColor color, VoidCallback? onTap) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: isDark
                  ? color[900]!.withValues(alpha: 0.3)
                  : color[100],
              shape: BoxShape.circle,
              border:
                  Border.all(color: isDark ? color[800]! : color[200]!),
            ),
            child: Icon(icon,
                size: 28, color: isDark ? color[300] : color[700]),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: isDark
                  ? AppColors.textSecondaryDark
                  : AppColors.textSecondaryLight,
            ),
          ),
        ],
      ),
    );
  }
}

class _BackgroundBlob extends StatelessWidget {
  final Color color;
  final double size;
  final double alpha;

  const _BackgroundBlob({
    required this.color,
    required this.size,
    required this.alpha,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withValues(alpha: alpha),
        shape: BoxShape.circle,
      ),
    );
  }
}
