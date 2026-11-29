import 'package:flutter/material.dart';

import '../data/app_repository.dart';
import '../routes/app_routes.dart';
import '../theme/app_theme.dart';

/// First screen: fades the logo in while saved data loads, then opens
/// onboarding, login or home.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    // Start the fade-in right after the first frame is drawn.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _visible = true);
    });
    _start();
  }

  Future<void> _start() async {
    final repo = AppRepository.instance;
    // Load saved data and wait at least 2 seconds so the logo is seen.
    await Future.wait([
      repo.load(),
      Future.delayed(const Duration(seconds: 2)),
    ]);
    if (!mounted) return;

    final String next;
    if (!repo.hasSeenOnboarding) {
      next = AppRoutes.onboarding;
    } else if (!repo.isLoggedIn) {
      next = AppRoutes.login;
    } else {
      next = AppRoutes.main;
    }
    Navigator.pushReplacementNamed(context, next);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      backgroundColor: colors.primary,
      body: Center(
        child: AnimatedOpacity(
          opacity: _visible ? 1 : 0,
          duration: const Duration(milliseconds: 900),
          child: AnimatedScale(
            scale: _visible ? 1 : 0.8,
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeOutBack,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                  child: Image.asset(
                    'assets/images/app_logo.png',
                    width: 120,
                    height: 120,
                    semanticLabel: 'KonsultaKo logo',
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  'KonsultaKo',
                  style: theme.textTheme.headlineMedium?.copyWith(
                    color: colors.onPrimary,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Your barangay health center, in your pocket',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onPrimary,
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl),
                SizedBox(
                  width: 28,
                  height: 28,
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    color: colors.onPrimary,
                    semanticsLabel: 'Loading',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
