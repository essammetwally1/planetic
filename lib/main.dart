import 'package:flutter/material.dart';

// WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
// FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);
// FlutterNativeSplash.remove();

//git clone https://github.com/essammetwally1/Flutter-Animated-Onboarding.git /home/essam/Essam/Projects/onboarding_app
//rm -rf android
//flutter create .

void main() {
  runApp(Planetic());
}

class Planetic extends StatelessWidget {
  const Planetic({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      routes: {HomeScreen.routeName: (context) => HomeScreen()},
    );
  }
}

class HomeScreen extends StatelessWidget {
  static const String routeName = '/home';
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold();
  }
}
