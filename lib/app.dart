// lib/app.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_theme.dart';
import 'providers/app_providers.dart';
import 'screens/splash_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/home_shell.dart';

class HealthTrackApp extends ConsumerWidget {
  const HealthTrackApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);

    return MaterialApp(
      title: 'HealthTrack AI',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: authState.when(
        loading: () => const SplashScreen(),
        error: (_, __) => const LoginScreen(),
        data: (user) => user != null ? const HomeShell() : const LoginScreen(),
      ),
    );
  }
}
