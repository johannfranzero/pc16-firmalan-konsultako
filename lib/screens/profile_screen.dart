import 'package:flutter/material.dart';

import '../data/app_repository.dart';
import '../models/appointment.dart';
import '../models/user_profile.dart';
import '../routes/app_routes.dart';
import '../theme/app_theme.dart';
import '../widgets/menu_tile.dart';

/// The user's profile with a summary and links to other screens.
class ProfileScreen extends StatefulWidget {
  final void Function([String? specialty]) onBrowseDoctors;

  const ProfileScreen({super.key, required this.onBrowseDoctors});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _repo = AppRepository.instance;

  Future<void> _editProfile() async {
    final result = await Navigator.pushNamed(
      context,
      AppRoutes.editProfile,
      arguments: _repo.profile,
    );
    if (!mounted || result is! UserProfile) return;
    setState(() => _repo.updateProfile(result));
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Profile updated')));
  }

  Future<void> _open(String route) async {
    final result = await Navigator.pushNamed(context, route);
    if (!mounted) return;
    setState(() {});
    if (result == true) widget.onBrowseDoctors();
  }

  Future<void> _confirmLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text(
          'Your bookings stay saved on this phone. You can log in again anytime.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Yes, log out'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await _repo.logout();
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.login,
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final profile = _repo.profile;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        automaticallyImplyLeading: false,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, AppSpacing.xl),
        children: [
          Center(
            child: CircleAvatar(
              radius: 52,
              backgroundColor: colors.primaryContainer,
              child: Text(
                profile.initials,
                style: theme.textTheme.headlineMedium?.copyWith(
                  color: colors.onPrimaryContainer,
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            profile.fullName,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge,
          ),
          Text(
            '${profile.barangay} • ${profile.phone}',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          // ---------------------------------------------- summary
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
              child: Row(
                children: [
                  _Count(
                    value: _repo
                        .appointmentsWithStatus(AppointmentStatus.upcoming)
                        .length,
                    label: 'Upcoming',
                  ),
                  _Count(
                    value: _repo
                        .appointmentsWithStatus(AppointmentStatus.completed)
                        .length,
                    label: 'Completed',
                  ),
                  _Count(
                    value: _repo.favoriteDoctors.length,
                    label: 'Favorites',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          // ---------------------------------------------- menu
          MenuTile(
            icon: Icons.person_outline_rounded,
            title: 'Edit Profile',
            onTap: _editProfile,
          ),
          MenuTile(
            icon: Icons.favorite_border_rounded,
            title: 'Favorite Doctors',
            onTap: () => _open(AppRoutes.favorites),
          ),
          MenuTile(
            icon: Icons.notifications_none_rounded,
            title: 'Notifications',
            subtitle: _repo.unreadCount == 0
                ? null
                : '${_repo.unreadCount} unread',
            onTap: () => _open(AppRoutes.notifications),
          ),
          MenuTile(
            icon: Icons.settings_outlined,
            title: 'Settings',
            onTap: () => _open(AppRoutes.settings),
          ),
          MenuTile(
            icon: Icons.logout_rounded,
            title: 'Logout',
            isDestructive: true,
            onTap: _confirmLogout,
          ),
        ],
      ),
    );
  }
}

class _Count extends StatelessWidget {
  final int value;
  final String label;

  const _Count({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Column(
        children: [
          Text(
            '$value',
            style: theme.textTheme.headlineSmall?.copyWith(
              color: theme.colorScheme.primary,
            ),
          ),
          Text(label, style: theme.textTheme.labelMedium),
        ],
      ),
    );
  }
}
