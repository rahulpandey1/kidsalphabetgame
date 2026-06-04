import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_theme.dart';
import 'core/router/app_router.dart';
import 'shared/services/storage_service.dart';
import 'shared/providers/providers.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = StorageService();
  await storage.init();

  runApp(
    ProviderScope(
      overrides: [
        storageServiceProvider.overrideWithValue(storage),
      ],
      child: const KidsPlayApp(),
    ),
  );
}

class KidsPlayApp extends ConsumerStatefulWidget {
  const KidsPlayApp({super.key});

  @override
  ConsumerState<KidsPlayApp> createState() => _KidsPlayAppState();
}

class _KidsPlayAppState extends ConsumerState<KidsPlayApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Start the looping background music when the app loads
    // Using a post-frame callback ensures the provider is fully ready
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(audioServiceProvider).playHomeMusic();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.hidden || state == AppLifecycleState.inactive) {
      ref.read(audioServiceProvider).pauseBackgroundMusic();
    } else if (state == AppLifecycleState.resumed) {
      ref.read(audioServiceProvider).resumeBackgroundMusic();
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Kids Play: Fun Puzzles & Games',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      routerConfig: appRouter,
    );
  }
}
