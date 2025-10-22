import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:planetic/app/app_theme.dart';
import 'package:planetic/core/widgets/custom_text_form_field.dart';
import 'package:planetic/shared/providers/setting_provider.dart';
import 'package:planetic/features/auth/presentation/provider/user_provider.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/widgets/custom_elevated_button.dart';
import '../../../../core/utils/utils.dart';
import '../../data/firebase_auth_service.dart';
import 'login_screen.dart';

class RegisterScreen extends StatefulWidget {
  static const routeName = '/register';
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final globalKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final nameController = TextEditingController();
  final passwordController = TextEditingController();

  bool isLoading = false;

  @override
  void dispose() {
    emailController.dispose();
    nameController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  String _mapFirebaseError(Object error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'email-already-in-use':
          return 'This email is already registered.';
        case 'invalid-email':
          return 'Please enter a valid email address.';
        case 'operation-not-allowed':
          return 'Email/password accounts are not enabled.';
        case 'weak-password':
          return 'Password is too weak.';
        default:
          return error.message ?? 'Registration failed.';
      }
    } else if (error is FirebaseException) {
      return error.message ?? 'Firebase error occurred.';
    }
    return 'Registration failed. Please try again.';
  }

  Future<void> _register() async {
    if (!globalKey.currentState!.validate()) return;
    if (isLoading) return;

    setState(() => isLoading = true);
    try {
      // If you keep your old facade:
      // final user = await FirebaseService.register(
      //   name: nameController.text.trim(),
      //   password: passwordController.text.trim(),
      //   email: emailController.text.trim(),
      // );

      // OR: service wrapper version:
      final auth = FirebaseAuthService();
      final user = await auth.register(
        name: nameController.text.trim(),
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      if (!mounted) return;
      context.read<UserProvider>().updateCurrentUser(user);

      Navigator.of(context).pushReplacementNamed(LoginScreen.routeName);
      Utils.showSuccessMessage('Register Success');
    } catch (error) {
      log('Registration error: $error');
      Utils.showErrorMessage(_mapFirebaseError(error));
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<SettingsProvider>().isDark;

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          'Register',
          style: Theme.of(context).textTheme.titleLarge!.copyWith(
            color: AppTheme.primary,
            shadows: [
              Shadow(
                color: AppTheme.black.withValues(alpha: 0.5),
                blurRadius: 1,
              ),
            ],
          ),
        ),
      ),
      body: AbsorbPointer(
        absorbing: isLoading,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Form(
            key: globalKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 16),
                ClipRRect(
                  borderRadius: BorderRadius.circular(28),
                  child: Image.asset(
                    'assets/logoimage.png',
                    width: 150,
                    height: 150,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(height: 50),

                CustomTextFormField(
                  isDark: isDark,
                  hintText: 'Name',
                  iconPathName: 'name',
                  controller: nameController,
                  validator: (value) {
                    final v = (value ?? '').trim();
                    if (v.isEmpty) return 'Enter Name';
                    if (v.length < 4) return 'Name must be 4 or more letters';
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                CustomTextFormField(
                  isDark: isDark,
                  hintText: 'Mail',
                  iconPathName: 'mail',
                  controller: emailController,
                  validator: (value) {
                    final v = (value ?? '').trim();
                    if (v.isEmpty) return 'Enter Email';
                    if (!RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(v)) {
                      return 'Enter a valid email address';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                CustomTextFormField(
                  isDark: isDark,
                  hintText: 'Password',
                  iconPathName: 'password',
                  controller: passwordController,
                  isPassword: true,
                  validator: (value) {
                    final v = (value ?? '').trim();
                    if (v.isEmpty) return 'Enter password';
                    if (v.length < 9) {
                      return 'Enter valid password -more than 9 letters-';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),

                CustomElevatedButton(
                  isLoading: isLoading,
                  onPressed: _register,
                  textElevatedButton: 'Create Account',
                ),
                const SizedBox(height: 10),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Already Have Account ?',
                      style: Theme.of(context).textTheme.titleMedium!.copyWith(
                        color: isDark
                            ? AppTheme.backgroundWhite
                            : AppTheme.black,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(
                        context,
                      ).pushReplacementNamed(LoginScreen.routeName),
                      child: const Text('Login'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
