// lib/app/auth_gate.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:planetic/features/auth/presentation/provider/user_provider.dart';
import 'package:planetic/features/events/presentation/provider/event_provider.dart';
import 'package:planetic/features/events/presentation/pages/home_screen.dart';
import 'package:planetic/features/auth/presentation/pages/login_screen.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});
  static const routeName = '/';

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final userProvider = context.read<UserProvider>();
      final restored = await userProvider.autoLogin();

      if (!mounted) return;

      if (restored) {
        await context.read<EventProvider>().getEvents();
        if (!mounted) return;
        Navigator.of(
          context,
        ).pushNamedAndRemoveUntil(HomeScreen.routeName, (r) => false);
      } else {
        Navigator.of(
          context,
        ).pushNamedAndRemoveUntil(LoginScreen.routeName, (r) => false);
      }
    });
  }

  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: Center(child: CircularProgressIndicator()));
}
