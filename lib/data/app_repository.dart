import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_notification.dart';
import '../models/appointment.dart';
import '../models/doctor.dart';
import '../models/user_profile.dart';
import 'sample_data.dart';

/// Holds all app data in memory and saves it to the phone with
/// shared_preferences, so bookings survive closing the app.
///
/// This class does NOT rebuild the UI by itself. Screens call a method
/// here (e.g. [addAppointment]) and then call setState() so the change
/// shows on screen immediately.
class AppRepository {
  AppRepository._();

  /// The one shared instance used by every screen.
  static final AppRepository instance = AppRepository._();

  // Keys used in shared_preferences.
  static const _kAppointments = 'appointments';
  static const _kNotifications = 'notifications';
  static const _kFavorites = 'favorite_doctor_ids';
  static const _kProfile = 'profile';
  static const _kThemeMode = 'theme_mode';
  static const _kLoggedIn = 'logged_in';
  static const _kOnboarded = 'onboarded';
  static const _kReminders = 'setting_reminders';
  static const _kHealthTips = 'setting_health_tips';
  static const _kLocalPassword = 'local_password';

  late SharedPreferences _prefs;

  List<Doctor> doctors = [];
  List<Appointment> appointments = [];
  List<AppNotification> notifications = [];
  UserProfile profile = SampleData.defaultProfile;

  bool isLoggedIn = false;
  bool hasSeenOnboarding = false;
  bool remindersEnabled = true;
  bool healthTipsEnabled = true;

  /// The only value watched by a listener (in main.dart), because the
  /// dark mode switch must rebuild the whole MaterialApp.
  final ValueNotifier<ThemeMode> themeMode = ValueNotifier(ThemeMode.light);

  /// True after [fetchDoctors] has run once, so the loading spinner
  /// only shows on the first visit to the Doctors tab.
  bool doctorsLoaded = false;

  int _idCounter = 0;

  // ------------------------------------------------------------ loading

  /// Reads saved data, or falls back to the sample data on first launch.
  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    doctors = SampleData.doctors();

    final favoriteIds = _prefs.getStringList(_kFavorites) ?? ['d2'];
    for (final doctor in doctors) {
      doctor.isFavorite = favoriteIds.contains(doctor.id);
    }

    final savedAppointments = _prefs.getString(_kAppointments);
    appointments = savedAppointments == null
        ? SampleData.appointments(doctors)
        : (jsonDecode(savedAppointments) as List)
              .map(
                (e) =>
                    Appointment.fromJson(e as Map<String, dynamic>, doctorById),
              )
              .toList();

    final savedNotifications = _prefs.getString(_kNotifications);
    notifications = savedNotifications == null
        ? SampleData.notifications()
        : (jsonDecode(savedNotifications) as List)
              .map((e) => AppNotification.fromJson(e as Map<String, dynamic>))
              .toList();

    final savedProfile = _prefs.getString(_kProfile);
    profile = savedProfile == null
        ? SampleData.defaultProfile
        : UserProfile.fromJson(
            jsonDecode(savedProfile) as Map<String, dynamic>,
          );

    themeMode.value = ThemeMode.values.byName(
      _prefs.getString(_kThemeMode) ?? 'light',
    );
    isLoggedIn = _prefs.getBool(_kLoggedIn) ?? false;
    hasSeenOnboarding = _prefs.getBool(_kOnboarded) ?? false;
    remindersEnabled = _prefs.getBool(_kReminders) ?? true;
    healthTipsEnabled = _prefs.getBool(_kHealthTips) ?? true;
  }

  /// Simulates downloading the doctor list (R12: Future.delayed).
  Future<List<Doctor>> fetchDoctors() async {
    await Future.delayed(const Duration(milliseconds: 1200));
    doctorsLoaded = true;
    return doctors;
  }

  Doctor doctorById(String id) => doctors.firstWhere((d) => d.id == id);

  /// A unique id for new appointments and notifications.
  String newId(String prefix) =>
      '$prefix${DateTime.now().microsecondsSinceEpoch}${_idCounter++}';

  // ------------------------------------------------------------ queries

  List<Appointment> appointmentsWithStatus(AppointmentStatus status) {
    final list = appointments.where((a) => a.status == status).toList();
    // Upcoming: soonest first. Completed / cancelled: newest first.
    list.sort(
      (a, b) => status == AppointmentStatus.upcoming
          ? a.dateTime.compareTo(b.dateTime)
          : b.dateTime.compareTo(a.dateTime),
    );
    return list;
  }

  List<Appointment> upcomingOn(DateTime day) => appointmentsWithStatus(
    AppointmentStatus.upcoming,
  ).where((a) => DateUtils.isSameDay(a.dateTime, day)).toList();

  List<Doctor> get favoriteDoctors =>
      doctors.where((d) => d.isFavorite).toList();

  int get unreadCount => notifications.where((n) => !n.isRead).length;

  /// True if [doctor] already has an upcoming booking at [dateTime].
  /// [ignoreId] skips the appointment being edited.
  bool isSlotTaken(Doctor doctor, DateTime dateTime, {String? ignoreId}) {
    return appointments.any(
      (a) =>
          a.id != ignoreId &&
          a.isUpcoming &&
          a.doctor.id == doctor.id &&
          a.dateTime == dateTime,
    );
  }

  // ------------------------------------------------------------ appointments

  void addAppointment(Appointment appointment) {
    appointments.add(appointment);
    _notify(
      'Appointment booked',
      'Your visit with ${appointment.doctor.displayName} is booked.',
      NotificationType.appointment,
    );
    _saveAppointments();
  }

  void updateAppointment(Appointment original, Appointment edited) {
    original.updateFrom(edited);
    _saveAppointments();
  }

  void cancelAppointment(Appointment appointment, String reason) {
    appointment.cancel(reason);
    _saveAppointments();
  }

  void restoreAppointment(Appointment appointment) {
    appointment.restore();
    _saveAppointments();
  }

  void completeAppointment(Appointment appointment) {
    appointment.complete();
    _saveAppointments();
  }

  void reviewAppointment(Appointment appointment, int stars, String comment) {
    appointment.addReview(stars, comment);
    _saveAppointments();
  }

  void deleteAppointment(Appointment appointment) {
    appointments.remove(appointment);
    _saveAppointments();
  }

  /// Puts a deleted appointment back (used by "Undo").
  void insertAppointment(Appointment appointment) {
    appointments.add(appointment);
    _saveAppointments();
  }

  // ------------------------------------------------------------ favorites

  void toggleFavorite(Doctor doctor) {
    doctor.toggleFavorite();
    _prefs.setStringList(
      _kFavorites,
      favoriteDoctors.map((d) => d.id).toList(),
    );
  }

  // ------------------------------------------------------------ notifications

  void markNotificationRead(AppNotification notification) {
    notification.markAsRead();
    _saveNotifications();
  }

  void markAllNotificationsRead() {
    for (final n in notifications) {
      n.markAsRead();
    }
    _saveNotifications();
  }

  void removeNotification(AppNotification notification) {
    notifications.remove(notification);
    _saveNotifications();
  }

  void insertNotification(int index, AppNotification notification) {
    notifications.insert(index, notification);
    _saveNotifications();
  }

  void _notify(String title, String message, NotificationType type) {
    notifications.insert(
      0,
      AppNotification(
        id: newId('n'),
        title: title,
        message: message,
        createdAt: DateTime.now(),
        type: type,
      ),
    );
    _saveNotifications();
  }

  // ------------------------------------------------------------ account

  /// Simulated login: checks the email and password against the one
  /// local account (the demo account, or the one made in Sign Up).
  Future<bool> login(String email, String password) async {
    await Future.delayed(const Duration(milliseconds: 1200));
    final savedPassword =
        _prefs.getString(_kLocalPassword) ?? SampleData.demoPassword;
    final ok =
        email.trim().toLowerCase() == profile.email.toLowerCase() &&
        password == savedPassword;
    if (ok) {
      isLoggedIn = true;
      await _prefs.setBool(_kLoggedIn, true);
    }
    return ok;
  }

  /// Simulated sign up: replaces the local account on this phone.
  /// Demo only: the password is kept as plain text on the device.
  Future<void> signUp(UserProfile newProfile, String password) async {
    await Future.delayed(const Duration(milliseconds: 1200));
    updateProfile(newProfile);
    await _prefs.setString(_kLocalPassword, password);
    isLoggedIn = true;
    await _prefs.setBool(_kLoggedIn, true);
  }

  Future<void> logout() async {
    isLoggedIn = false;
    await _prefs.setBool(_kLoggedIn, false);
  }

  void updateProfile(UserProfile newProfile) {
    profile = newProfile;
    _prefs.setString(_kProfile, jsonEncode(profile.toJson()));
  }

  Future<void> completeOnboarding() async {
    hasSeenOnboarding = true;
    await _prefs.setBool(_kOnboarded, true);
  }

  // ------------------------------------------------------------ settings

  void setDarkMode(bool isDark) {
    themeMode.value = isDark ? ThemeMode.dark : ThemeMode.light;
    _prefs.setString(_kThemeMode, themeMode.value.name);
  }

  void setReminders(bool value) {
    remindersEnabled = value;
    _prefs.setBool(_kReminders, value);
  }

  void setHealthTips(bool value) {
    healthTipsEnabled = value;
    _prefs.setBool(_kHealthTips, value);
  }

  /// Clears saved bookings, favorites and notifications and reloads the
  /// sample data. Keeps the login, profile and theme.
  Future<void> resetDemoData() async {
    await _prefs.remove(_kAppointments);
    await _prefs.remove(_kNotifications);
    await _prefs.remove(_kFavorites);
    doctorsLoaded = false;
    await load();
  }

  // ------------------------------------------------------------ saving

  void _saveAppointments() {
    _prefs.setString(
      _kAppointments,
      jsonEncode(appointments.map((a) => a.toJson()).toList()),
    );
  }

  void _saveNotifications() {
    _prefs.setString(
      _kNotifications,
      jsonEncode(notifications.map((n) => n.toJson()).toList()),
    );
  }
}
