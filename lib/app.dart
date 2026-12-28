import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/router.dart';
import 'core/theme.dart';
import 'core/theme_mode.dart';
import 'features/workout/pending_workouts_provider.dart';

class AlphaLiftApp extends ConsumerStatefulWidget {
  const AlphaLiftApp({super.key});

  @override
  ConsumerState<AlphaLiftApp> createState() => _AlphaLiftAppState();
}

class _AlphaLiftAppState extends ConsumerState<AlphaLiftApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Po navratu do aplikace zkusi nahrat workouty dokoncene bez pripojeni.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.read(pendingWorkoutsProvider.notifier).sync();
    }
  }

  /// Uzivatel zmenil tmavy/svetly rezim v systemu (plati u volby "System").
  @override
  void didChangePlatformBrightness() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    // Nacte frontu hned pri startu, aby se nahravani spustilo samo.
    ref.watch(pendingWorkoutsProvider);

    final mode = ref.watch(themeModeProvider);
    final brightness = resolveBrightness(
      mode,
      WidgetsBinding.instance.platformDispatcher.platformBrightness,
    );
    if (brightness != AppTheme.brightness) {
      AppTheme.brightness = brightness;
      // Barvy z AppTheme se ctou primo, takze se obnovi jen widgety, ktere se
      // znovu sestavi. Po zmene rezimu proto znovu sestavime cely strom
      // (stav obrazovek zustane zachovan).
      WidgetsBinding.instance.addPostFrameCallback((_) {
        WidgetsBinding.instance.reassembleApplication();
      });
    }

    final router = ref.watch(routerProvider);
    return MaterialApp.router(
      title: 'AlphaLift',
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: mode,
      routerConfig: router,
      debugShowCheckedModeBanner: false,
    );
  }
}
