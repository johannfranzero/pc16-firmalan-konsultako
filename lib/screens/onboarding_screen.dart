import 'package:flutter/material.dart';

import '../data/app_repository.dart';
import '../routes/app_routes.dart';
import '../theme/app_theme.dart';

/// Three intro pages the user swipes through (PageView swipe gesture).
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingPage {
  final String imagePath;
  final String title;
  final String message;

  const _OnboardingPage(this.imagePath, this.title, this.message);
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const _pages = [
    _OnboardingPage(
      'assets/images/onboarding_clinic.png',
      'Your health center, in your pocket',
      'See which doctors are in at the barangay health center and when '
          'they hold clinic.',
    ),
    _OnboardingPage(
      'assets/images/onboarding_schedule.png',
      'Book a check-up, skip the long line',
      'Pick a doctor, a day and a time slot. Your booking is saved on '
          'your phone, even without internet.',
    ),
    _OnboardingPage(
      'assets/images/empty_notifications.png',
      'Never miss a visit',
      'Keep track of upcoming check-ups for your whole family, and rate '
          'each visit after.',
    ),
  ];

  final _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _isLast => _page == _pages.length - 1;

  Future<void> _finish() async {
    await AppRepository.instance.completeOnboarding();
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, AppRoutes.login);
  }

  void _next() {
    if (_isLast) {
      _finish();
    } else {
      _controller.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(onPressed: _finish, child: const Text('Skip')),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _pages.length,
                onPageChanged: (index) => setState(() => _page = index),
                itemBuilder: (context, index) {
                  final page = _pages[index];
                  return SingleChildScrollView(
                    padding: AppSpacing.screen,
                    child: Column(
                      children: [
                        const SizedBox(height: AppSpacing.lg),
                        Image.asset(
                          page.imagePath,
                          height: 260,
                          excludeFromSemantics: true,
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        Text(
                          page.title,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            color: colors.primary,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          page.message,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            // Page dots: the current one stretches (AnimatedContainer).
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < _pages.length; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    margin: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.xs,
                    ),
                    width: i == _page ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: i == _page
                          ? colors.primary
                          : colors.primaryContainer,
                      borderRadius: BorderRadius.circular(AppSpacing.sm),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                20,
                AppSpacing.xl,
                20,
                AppSpacing.xl,
              ),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _next,
                  child: Text(_isLast ? 'Get Started' : 'Next'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
