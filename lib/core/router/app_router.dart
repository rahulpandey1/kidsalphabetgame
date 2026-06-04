import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/splash/splash_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/rewards/rewards_screen.dart';
import '../../features/rewards/badges_screen.dart';
import '../../features/settings/parent_settings_screen.dart';
import '../../features/games/alphabet_pop/alphabet_pop_screen.dart';
import '../../features/games/alphabet_match/alphabet_match_screen.dart';
import '../../features/games/musical_abc/musical_abc_screen.dart';
import '../../features/games/word_builder/word_builder_screen.dart';
import '../../features/games/letter_tracing/letter_tracing_screen.dart';
import '../../features/games/alphabet_sequence/alphabet_sequence_screen.dart';
import '../../features/games/memory_pairs/memory_pairs_screen.dart';

final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

final GoRouter appRouter = GoRouter(
  navigatorKey: rootNavigatorKey,
  initialLocation: '/splash',
  routes: [
    GoRoute(
      path: '/splash',
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: '/home',
      builder: (context, state) => const HomeScreen(),
    ),
    GoRoute(
      path: '/rewards',
      builder: (context, state) => RewardsScreen(extras: state.extra as Map<String, dynamic>?),
    ),
    GoRoute(
      path: '/badges',
      builder: (context, state) => const BadgesScreen(),
    ),
    GoRoute(
      path: '/settings',
      builder: (context, state) => const ParentSettingsScreen(),
    ),
    GoRoute(
      path: '/game/:gameId',
      builder: (context, state) {
        final gameId = state.pathParameters['gameId']!;
        return _buildGameScreen(gameId);
      },
    ),
  ],
);

Widget _buildGameScreen(String gameId) {
  switch (gameId) {
    case 'alphabet_pop':
      return const AlphabetPopScreen();
    case 'alphabet_match':
      return const AlphabetMatchScreen();
    case 'musical_abc':
      return const MusicalAbcScreen();
    case 'word_builder':
      return const WordBuilderScreen();
    case 'letter_tracing':
      return const LetterTracingScreen();
    case 'alphabet_sequence':
      return const AlphabetSequenceScreen();
    case 'memory_pairs':
      return const MemoryPairsScreen();
    default:
      return const HomeScreen();
  }
}
