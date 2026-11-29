import 'package:flutter/material.dart';

import '../data/app_repository.dart';
import '../theme/app_theme.dart';
import '../widgets/menu_tile.dart';

/// Dark mode, notification preferences and demo data reset.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _repo = AppRepository.instance;

  bool get _isDark => _repo.themeMode.value == ThemeMode.dark;

  Future<void> _confirmReset() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset demo data?'),
        content: const Text(
          'This brings back the sample doctors, bookings and notifications. '
          'Your own bookings will be deleted.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await _repo.resetDemoData();
    if (!mounted) return;
    setState(() {});
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Sample data restored')));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    Widget sectionTitle(String text) => Padding(
      padding: const EdgeInsets.only(top: AppSpacing.lg, bottom: AppSpacing.xs),
      child: Text(
        text,
        style: theme.textTheme.titleSmall?.copyWith(
          color: theme.colorScheme.primary,
        ),
      ),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, AppSpacing.xl),
        children: [
          sectionTitle('Appearance'),
          MenuTile(
            icon: _isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
            title: 'Dark mode',
            subtitle: 'Easier on the eyes at night',
            trailing: Switch(
              value: _isDark,
              onChanged: (value) => setState(() => _repo.setDarkMode(value)),
            ),
          ),
          sectionTitle('Notifications'),
          MenuTile(
            icon: Icons.alarm_rounded,
            title: 'Appointment reminders',
            subtitle: 'Show reminders before a visit',
            trailing: Switch(
              value: _repo.remindersEnabled,
              onChanged: (value) => setState(() => _repo.setReminders(value)),
            ),
          ),
          MenuTile(
            icon: Icons.health_and_safety_outlined,
            title: 'Health tips',
            subtitle: 'News and tips from the health center',
            trailing: Switch(
              value: _repo.healthTipsEnabled,
              onChanged: (value) => setState(() => _repo.setHealthTips(value)),
            ),
          ),
          sectionTitle('Data'),
          MenuTile(
            icon: Icons.restart_alt_rounded,
            title: 'Reset demo data',
            subtitle: 'Bring back the sample bookings',
            onTap: _confirmReset,
          ),
          sectionTitle('About'),
          const MenuTile(
            icon: Icons.info_outline_rounded,
            title: 'KonsultaKo 1.0.0',
            subtitle: 'Works offline. All data stays on this phone.',
          ),
        ],
      ),
    );
  }
}
