// lib/app/auth_gate.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:planetic/features/auth/presentation/provider/user_provider.dart';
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
    // Kick off auto-login after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final ok = await context.read<UserProvider>().autoLogin();
      if (!mounted) return;
      if (ok) {
        Navigator.pushReplacementNamed(context, HomeScreen.routeName);
      } else {
        Navigator.pushReplacementNamed(context, LoginScreen.routeName);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // simple splash while deciding
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
