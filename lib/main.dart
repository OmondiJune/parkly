import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'config/app_theme.dart';
import 'providers/app_providers.dart';
import 'services/notification_service.dart';
import 'views/auth/login_screen.dart';
import 'views/main_shell.dart';
import 'views/splash_screen.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await Hive.initFlutter();
  await NotificationService.initialize();

  runApp(
    const ProviderScope(
      child: Parkly(),
    ),
  );
}

class Parkly extends ConsumerWidget {
  const Parkly({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = ref.watch(themeModeProvider);

    return MaterialApp(
      title: 'Parkly',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme(),
      darkTheme: AppTheme.darkTheme(),
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
      home: const AppRouter(),
    );
  }
}

class AppRouter extends ConsumerStatefulWidget {
  const AppRouter({super.key});

  @override
  ConsumerState<AppRouter> createState() => _AppRouterState();
}

class _AppRouterState extends ConsumerState<AppRouter> {
  bool _minSplashElapsed = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _minSplashElapsed = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authStateProvider);

    // Show splash until both the timer has elapsed AND auth has resolved
    if (!_minSplashElapsed || authState.isLoading) {
      return const SplashScreen();
    }

    return authState.when(
      loading: () => const SplashScreen(),
      error: (error, stack) => const LoginScreen(),
      data: (user) {
        if (user == null) return const LoginScreen();

        WidgetsBinding.instance.addPostFrameCallback((_) {
          ref.read(parkingServiceProvider).seedParkingData();
        });

        return const MainShell();
      },
    );
  }
}