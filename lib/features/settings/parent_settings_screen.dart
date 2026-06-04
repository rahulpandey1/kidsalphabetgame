import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/providers/providers.dart';
import '../../shared/widgets/bottom_nav.dart';

class ParentSettingsScreen extends ConsumerStatefulWidget {
  const ParentSettingsScreen({super.key});

  @override
  ConsumerState<ParentSettingsScreen> createState() => _ParentSettingsScreenState();
}

class _ParentSettingsScreenState extends ConsumerState<ParentSettingsScreen> {
  bool _authenticated = false;
  final _pinController = TextEditingController();

  @override
  void dispose() {
    _pinController.dispose();
    super.dispose();
  }

  void _tryPin() {
    final progress = ref.read(userProgressProvider);
    if (progress.pinHash == null || _pinController.text == progress.pinHash) {
      setState(() => _authenticated = true);
    }
    _pinController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final progress = ref.watch(userProgressProvider);

    if (!_authenticated && progress.pinHash != null) {
      return _buildPinGate();
    }

    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Center(
                child: Text(
                  'Parental Controls',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF1A1A2E),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Sound & Music section (from Stitch)
              _sectionHeader(Icons.volume_up, 'Sound & Music'),
              const SizedBox(height: 12),
              _settingsCard([
                _toggleRow('Background Music', 'Play soft tunes during games', progress.musicEnabled, (v) {
                  ref.read(userProgressProvider.notifier).updateSettings(musicEnabled: v);
                }),
                const Divider(height: 1),
                _toggleRow('Sound Effects', 'Fun sounds for correct answers', progress.soundEnabled, (v) {
                  ref.read(userProgressProvider.notifier).updateSettings(soundEnabled: v);
                }),
              ]),

              const SizedBox(height: 24),

              // Daily Screen Time (from Stitch)
              _sectionHeader(Icons.timer, 'Daily Screen Time'),
              const SizedBox(height: 12),
              _settingsCard([
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('${progress.dailyLimitMinutes} minutes', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                          Text('per day', style: TextStyle(fontSize: 13, color: Colors.grey[500])),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SliderTheme(
                        data: SliderTheme.of(context).copyWith(
                          activeTrackColor: AppColors.primary,
                          inactiveTrackColor: AppColors.primary.withValues(alpha: 0.15),
                          thumbColor: AppColors.primary,
                          trackHeight: 6,
                        ),
                        child: Slider(
                          value: progress.dailyLimitMinutes.toDouble(),
                          min: 15,
                          max: 120,
                          divisions: 7,
                          onChanged: (v) {
                            ref.read(userProgressProvider.notifier).updateSettings(dailyLimitMinutes: v.toInt());
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ]),

              const SizedBox(height: 24),

              // Game Difficulty (from Stitch)
              _sectionHeader(Icons.extension, 'Game Difficulty'),
              const SizedBox(height: 12),
              _settingsCard([
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      _diffChip('Easy', progress.difficulty == 'easy', () {
                        ref.read(userProgressProvider.notifier).updateSettings(difficulty: 'easy');
                      }),
                      const SizedBox(width: 8),
                      _diffChip('Medium', progress.difficulty == 'medium', () {
                        ref.read(userProgressProvider.notifier).updateSettings(difficulty: 'medium');
                      }),
                      const SizedBox(width: 8),
                      _diffChip('Hard', progress.difficulty == 'hard', () {
                        ref.read(userProgressProvider.notifier).updateSettings(difficulty: 'hard');
                      }),
                    ],
                  ),
                ),
              ]),

              const SizedBox(height: 24),

              // PIN management
              _sectionHeader(Icons.lock, 'PIN Protection'),
              const SizedBox(height: 12),
              _settingsCard([
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      TextField(
                        controller: _pinController,
                        obscureText: true,
                        keyboardType: TextInputType.number,
                        maxLength: 4,
                        decoration: InputDecoration(
                          hintText: progress.pinHash != null ? 'Change PIN' : 'Set a 4-digit PIN',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                          filled: true,
                          fillColor: const Color(0xFFF9FAFB),
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () {
                            if (_pinController.text.length == 4) {
                              ref.read(userProgressProvider.notifier).updateSettings(pinHash: _pinController.text);
                              _pinController.clear();
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('PIN set!')),
                              );
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          child: const Text('Save PIN', style: TextStyle(fontWeight: FontWeight.w700)),
                        ),
                      ),
                    ],
                  ),
                ),
              ]),

              const SizedBox(height: 24),

              // Reset
              Center(
                child: TextButton(
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: const Text('Reset Progress?'),
                        content: const Text('This will erase all stars and badges.'),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                          TextButton(
                            onPressed: () {
                              ref.read(userProgressProvider.notifier).resetProgress();
                              Navigator.pop(context);
                            },
                            child: const Text('Reset', style: TextStyle(color: Colors.red)),
                          ),
                        ],
                      ),
                    );
                  },
                  child: const Text('Reset All Progress', style: TextStyle(color: Colors.red)),
                ),
              ),

              const SizedBox(height: 16),

              // Footer (from Stitch)
              Center(
                child: Column(
                  children: [
                    _learningJourney(progress),
                    const SizedBox(height: 8),
                    Text('Fun Learning Games v2.4.0', style: TextStyle(fontSize: 12, color: Colors.grey[400])),
                  ],
                ),
              ),

              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const BottomNavBar(currentIndex: 2),
    );
  }

  Widget _buildPinGate() {
    return Scaffold(
      backgroundColor: AppColors.backgroundLight,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(40),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: const Icon(Icons.lock, size: 40, color: AppColors.primary),
              ),
              const SizedBox(height: 24),
              const Text('Parental Gate', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              Text('Enter your PIN to continue', style: TextStyle(color: Colors.grey[500])),
              const SizedBox(height: 24),
              TextField(
                controller: _pinController,
                obscureText: true,
                keyboardType: TextInputType.number,
                maxLength: 4,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 24, letterSpacing: 12),
                decoration: InputDecoration(
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
                  filled: true,
                  fillColor: Colors.white,
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _tryPin,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(50)),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text('Unlock', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionHeader(IconData icon, String title) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.primary),
        const SizedBox(width: 8),
        Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF1A1A2E))),
      ],
    );
  }

  Widget _settingsCard(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(children: children),
    );
  }

  Widget _toggleRow(String title, String subtitle, bool value, Function(bool) onChanged) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                Text(subtitle, style: TextStyle(fontSize: 12, color: Colors.grey[500])),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: AppColors.primary,
          ),
        ],
      ),
    );
  }

  Widget _diffChip(String label, bool selected, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : const Color(0xFFF3F4F6),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: selected ? Colors.white : Colors.grey[600],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _learningJourney(dynamic progress) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.auto_graph, color: AppColors.primary, size: 20),
          SizedBox(width: 8),
          Text('Learning Journey', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
