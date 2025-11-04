import 'package:flutter/material.dart';
import 'package:planetic/app/auth_gate.dart';
import 'package:planetic/features/onboarding/data/onboarding_prefs.dart';
import 'package:planetic/features/onboarding/presentation/onboarding_screen.dart';

class Bootstrap extends StatefulWidget {
  static const String routeName = '/';
  const Bootstrap({super.key});

  @override
  State<Bootstrap> createState() => _BootstrapState();
}

class _BootstrapState extends State<Bootstrap> {
  @override
  void initState() {
    super.initState();
    _decide();
  }

  Future<void> _decide() async {
    final seen = await OnboardingPrefs.isSeen();
    if (!mounted) return;
    if (seen) {
      Navigator.of(context).pushReplacementNamed(AuthGate.routeName);
    } else {
      Navigator.of(context).pushReplacementNamed(OnboardingScreen.routeName);
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
