import 'package:flutter/material.dart';

import '../widgets/app_bottom_nav_bar.dart';
import 'appointments_screen.dart';
import 'doctors_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';

/// Holds the four main tabs and the bottom navigation bar (R6).
class MainScreen extends StatefulWidget {
  final int initialTab;

  const MainScreen({super.key, this.initialTab = 0});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  static const homeTab = 0;
  static const doctorsTab = 1;
  static const appointmentsTab = 2;
  static const profileTab = 3;

  static const _items = [
    NavItem(
      icon: Icons.home_outlined,
      activeIcon: Icons.home_rounded,
      label: 'Home',
    ),
    NavItem(
      icon: Icons.medical_services_outlined,
      activeIcon: Icons.medical_services_rounded,
      label: 'Doctors',
    ),
    NavItem(
      icon: Icons.calendar_month_outlined,
      activeIcon: Icons.calendar_month_rounded,
      label: 'Visits',
    ),
    NavItem(
      icon: Icons.person_outline_rounded,
      activeIcon: Icons.person_rounded,
      label: 'Profile',
    ),
  ];

  late int _index = widget.initialTab;

  /// Specialty picked on the Home screen, passed to the Doctors tab.
  String? _specialtyFilter;

  void _openDoctors([String? specialty]) {
    setState(() {
      _specialtyFilter = specialty;
      _index = doctorsTab;
    });
  }

  void _openTab(int index) {
    setState(() {
      // Leaving the Doctors tab clears the Home shortcut filter.
      if (index != doctorsTab) _specialtyFilter = null;
      _index = index;
    });
  }

  /// Builds the selected tab fresh every time, so it always shows the
  /// latest data from the repository.
  Widget _buildTab() {
    return switch (_index) {
      doctorsTab => DoctorsScreen(
        // A new key re-creates the screen when the filter changes.
        key: ValueKey(_specialtyFilter),
        initialSpecialty: _specialtyFilter,
      ),
      appointmentsTab => AppointmentsScreen(onFindDoctor: _openDoctors),
      profileTab => ProfileScreen(onBrowseDoctors: _openDoctors),
      _ => HomeScreen(
        onBrowseDoctors: _openDoctors,
        onOpenAppointments: () => _openTab(appointmentsTab),
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    // Android back button: go to Home first instead of closing the app.
    return PopScope(
      canPop: _index == homeTab,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _openTab(homeTab);
      },
      child: Scaffold(
        body: _buildTab(),
        bottomNavigationBar: AppBottomNavBar(
          items: _items,
          currentIndex: _index,
          onTap: _openTab,
        ),
      ),
    );
  }
}
