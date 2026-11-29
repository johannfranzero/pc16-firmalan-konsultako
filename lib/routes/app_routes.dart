import 'package:flutter/material.dart';

import '../models/appointment.dart';
import '../models/doctor.dart';
import '../models/user_profile.dart';
import '../screens/book_appointment_screen.dart';
import '../screens/cancel_appointment_screen.dart';
import '../screens/doctor_detail_screen.dart';
import '../screens/edit_profile_screen.dart';
import '../screens/favorites_screen.dart';
import '../screens/login_screen.dart';
import '../screens/main_screen.dart';
import '../screens/notifications_screen.dart';
import '../screens/onboarding_screen.dart';
import '../screens/review_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/sign_up_screen.dart';
import '../screens/splash_screen.dart';

/// Named routes of the app (R6) and the page transition (R11).
///
/// Screens that need data receive it through `arguments`, e.g.
/// `Navigator.pushNamed(context, AppRoutes.doctorDetail, arguments: doctor)`.
class AppRoutes {
  AppRoutes._();

  static const splash = '/';
  static const onboarding = '/onboarding';
  static const login = '/login';
  static const signUp = '/sign-up';
  static const main = '/main';
  static const doctorDetail = '/doctor-detail';
  static const bookAppointment = '/book-appointment';
  static const cancelAppointment = '/cancel-appointment';
  static const review = '/review';
  static const favorites = '/favorites';
  static const notifications = '/notifications';
  static const editProfile = '/edit-profile';
  static const settings = '/settings';

  /// Called by MaterialApp every time a named route is pushed.
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    final args = settings.arguments;

    final Widget page = switch (settings.name) {
      splash => const SplashScreen(),
      onboarding => const OnboardingScreen(),
      login => const LoginScreen(),
      signUp => const SignUpScreen(),
      main => MainScreen(initialTab: args is int ? args : 0),
      doctorDetail => DoctorDetailScreen(doctor: args as Doctor),
      bookAppointment => BookAppointmentScreen(
        args: args as BookAppointmentArgs,
      ),
      cancelAppointment => CancelAppointmentScreen(
        appointment: args as Appointment,
      ),
      review => ReviewScreen(appointment: args as Appointment),
      favorites => const FavoritesScreen(),
      notifications => const NotificationsScreen(),
      editProfile => EditProfileScreen(profile: args as UserProfile),
      AppRoutes.settings => const SettingsScreen(),
      _ => const SplashScreen(),
    };

    return _fadeSlide(page, settings);
  }

  /// Custom page transition: the new page fades in while sliding a
  /// little from the right.
  static PageRouteBuilder<dynamic> _fadeSlide(
    Widget page,
    RouteSettings settings,
  ) {
    return PageRouteBuilder<dynamic>(
      settings: settings,
      transitionDuration: const Duration(milliseconds: 320),
      reverseTransitionDuration: const Duration(milliseconds: 260),
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween(
              begin: const Offset(0.08, 0),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
    );
  }
}
