import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:planetic/app/app_theme.dart';
import 'package:planetic/core/widgets/custom_text_form_field.dart';
import 'package:planetic/features/events/presentation/pages/home_screen.dart';
import 'package:planetic/shared/providers/setting_provider.dart';
import 'package:planetic/features/auth/presentation/provider/user_provider.dart';
import 'package:provider/provider.dart';

import '../../../../core/widgets/custom_elevated_button.dart';
import '../../../../core/utils/utils.dart';
import '../../data/user_storage_service.dart';
import '../../data/firebase_auth_service.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  static const routeName = '/login';
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final globalKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool isLoading = false;
  bool isGoogleLoading = false;
  bool rememberMe = false;

  @override
  void initState() {
    super.initState();
    _initRememberMe();
  }

  Future<void> _initRememberMe() async {
    final on = await UserStorageService.isRememberMeEnabled();
    if (!mounted) return;
    setState(() => rememberMe = on);
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (!globalKey.currentState!.validate()) return;
    if (isLoading) return;

    setState(() => isLoading = true);
    try {
      final auth = FirebaseAuthService();
      final user = await auth.login(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      // await UserStorageService.saveUserCredentials(
      //   userId: user.id,
      //   rememberMe: rememberMe,
      // );

      if (!mounted) return;
      context.read<UserProvider>().updateCurrentUser(user);

      // FIXED: Navigate to home screen instead of register screen
      Navigator.of(context).pushReplacementNamed(HomeScreen.routeName);

      Utils.showSuccessMessage('Login Success');
    } on AuthFriendlyException catch (error) {
      Utils.showErrorMessage(error.message);
    } catch (error) {
      log(error.toString());
      Utils.showErrorMessage('An unexpected error occurred. Please try again.');
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<SettingsProvider>().isDark;
    final Size size = MediaQuery.sizeOf(context);

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          'Login',
          style: Theme.of(
            context,
          ).textTheme.titleLarge!.copyWith(color: AppTheme.primary),
        ),
      ),
      body: AbsorbPointer(
        absorbing: isLoading || isGoogleLoading,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Form(
            key: globalKey,
            child: Column(
              children: [
                const SizedBox(height: 16),
                ClipRRect(
                  borderRadius: BorderRadius.circular(28),
                  child: Image.asset(
                    'assets/logoimage.png',
                    width: size.width * .3,
                    height: size.height * .1,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(height: 50),

                CustomTextFormField(
                  hintText: 'Email',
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
                  isDark: isDark,
                ),
                const SizedBox(height: 16),

                CustomTextFormField(
                  hintText: 'Password',
                  iconPathName: 'password',
                  controller: passwordController,
                  isPassword: true,
                  validator: (value) {
                    final v = (value ?? '').trim();
                    if (v.isEmpty) return 'Enter password';
                    if (v.length < 9) {
                      return 'Password should be -more than 9 letters-';
                    }
                    return null;
                  },
                  isDark: isDark,
                ),

                const SizedBox(height: 16),
                Row(
                  children: [
                    Checkbox(
                      value: rememberMe,
                      onChanged: (val) =>
                          setState(() => rememberMe = val ?? false),
                      fillColor: WidgetStateProperty.all(AppTheme.primary),
                      checkColor: AppTheme.backgroundWhite,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                      side: const BorderSide(color: AppTheme.primary, width: 2),
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    Text(
                      'Remember me',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ],
                ),

                const SizedBox(height: 24),
                CustomElevatedButton(
                  isLoading: isLoading,
                  onPressed: _login,
                  textElevatedButton: 'Login',
                ),
                const SizedBox(height: 10),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Don\'t Have Account?',
                      style: Theme.of(context).textTheme.titleMedium!.copyWith(
                        color: isDark
                            ? AppTheme.backgroundWhite
                            : AppTheme.black,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    TextButton(
                      onPressed: isLoading
                          ? null
                          : () => Navigator.of(
                              context,
                            ).pushReplacementNamed(RegisterScreen.routeName),
                      child: const Text('Create Account'),
                    ),
                  ],
                ),

                Row(
                  children: [
                    Expanded(
                      child: Divider(
                        thickness: 1,
                        indent: 30,
                        color: AppTheme.primary,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10.0),
                      child: Text(
                        'or',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    Expanded(
                      child: Divider(
                        thickness: 1,
                        endIndent: 30,
                        color: AppTheme.primary,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),
                CustomElevatedButton(
                  isGoogle: true,
                  isLoading: isGoogleLoading,
                  textElevatedButton: 'Continue With Google',
                  onPressed: () {
                    Utils.showErrorMessage('Google Sign-in not connected yet.');
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
