// lib/app/app.dart
import 'package:flutter/material.dart';
import 'package:planetic/app/app_theme.dart';
import 'package:planetic/features/auth/presentation/pages/register_screen.dart';
import 'package:planetic/features/events/presentation/pages/create_event_screen.dart';
import 'package:planetic/features/events/presentation/pages/home_screen.dart';
import 'package:planetic/shared/providers/setting_provider.dart';
import 'package:provider/provider.dart';

import '../features/onboarding/presentation/onboarding_screen.dart';
import '../features/auth/presentation/pages/login_screen.dart';
import 'auth_gate.dart';

class Planetic extends StatelessWidget {
  const Planetic({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<SettingsProvider>().isDark;

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Planetic',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,

      // Start here — it immediately routes to Home or Login
      initialRoute: AuthGate.routeName,
      routes: {
        AuthGate.routeName: (_) => const AuthGate(),
        HomeScreen.routeName: (_) => const HomeScreen(),
        LoginScreen.routeName: (_) => const LoginScreen(),
        RegisterScreen.routeName: (_) => const RegisterScreen(),
        CreateEventScreen.routeName: (_) => const CreateEventScreen(),
        OnboardingScreen.routeName: (_) => const OnboardingScreen(),
      },
    );
  }
}
