import 'package:flutter/material.dart';

import '../data/app_repository.dart';
import '../data/sample_data.dart';
import '../models/doctor.dart';
import '../routes/app_routes.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/appointment_card.dart';
import '../widgets/date_chip.dart';
import '../widgets/doctor_card.dart';
import '../widgets/section_header.dart';

/// Dashboard: greeting, this week's check-ups and the top doctors.
class HomeScreen extends StatefulWidget {
  /// Switches to the Doctors tab, optionally filtered by specialty.
  final void Function([String? specialty]) onBrowseDoctors;
  final VoidCallback onOpenAppointments;

  const HomeScreen({
    super.key,
    required this.onBrowseDoctors,
    required this.onOpenAppointments,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _repo = AppRepository.instance;
  DateTime _selectedDay = DateUtils.dateOnly(DateTime.now());

  /// Today plus the next 6 days.
  List<DateTime> get _week {
    final today = DateUtils.dateOnly(DateTime.now());
    return List.generate(7, (i) => today.add(Duration(days: i)));
  }

  List<Doctor> get _topDoctors {
    final sorted = [..._repo.doctors]
      ..sort((a, b) => b.rating.compareTo(a.rating));
    return sorted.take(3).toList();
  }

  /// Opens a screen and redraws Home when the user comes back, because
  /// favorites, bookings or notifications may have changed there.
  Future<void> _openAndRefresh(String route, {Object? arguments}) async {
    final result = await Navigator.pushNamed(
      context,
      route,
      arguments: arguments,
    );
    if (!mounted) return;
    setState(() {});
    // Favorites screen returns true when the user taps "Browse doctors".
    if (result == true) widget.onBrowseDoctors();
  }

  void _toggleFavorite(Doctor doctor) {
    setState(() => _repo.toggleFavorite(doctor));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            doctor.isFavorite
                ? 'Dr. ${doctor.name} added to favorites'
                : 'Dr. ${doctor.name} removed from favorites',
          ),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final profile = _repo.profile;
    final dayAppointments = _repo.upcomingOn(_selectedDay);

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.xl),
        children: [
          // ---------------------------------------------- greeting row
          Padding(
            padding: const EdgeInsets.fromLTRB(20, AppSpacing.md, 8, 0),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: colors.primaryContainer,
                  child: Text(
                    profile.initials,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: colors.onPrimaryContainer,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hi, Welcome Back',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.primary,
                        ),
                      ),
                      Text(
                        profile.fullName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium,
                      ),
                    ],
                  ),
                ),
                IconButton.filledTonal(
                  tooltip: 'Notifications',
                  onPressed: () => _openAndRefresh(AppRoutes.notifications),
                  icon: Badge(
                    isLabelVisible: _repo.unreadCount > 0,
                    label: Text('${_repo.unreadCount}'),
                    child: const Icon(Icons.notifications_none_rounded),
                  ),
                ),
                IconButton.filledTonal(
                  tooltip: 'Settings',
                  onPressed: () => _openAndRefresh(AppRoutes.settings),
                  icon: const Icon(Icons.settings_outlined),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          // ---------------------------------------------- shortcuts + search
          Padding(
            padding: AppSpacing.screen,
            child: Row(
              children: [
                _Shortcut(
                  icon: Icons.medical_services_outlined,
                  label: 'Doctors',
                  onTap: () => widget.onBrowseDoctors(),
                ),
                const SizedBox(width: AppSpacing.sm),
                _Shortcut(
                  icon: Icons.favorite_border_rounded,
                  label: 'Favorite',
                  onTap: () => _openAndRefresh(AppRoutes.favorites),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Semantics(
                    button: true,
                    label: 'Search doctors',
                    excludeSemantics: true,
                    child: InkWell(
                      onTap: () => widget.onBrowseDoctors(),
                      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                      child: Container(
                        height: 44,
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                        ),
                        decoration: BoxDecoration(
                          color: colors.primaryContainer,
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusLg,
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Search a doctor',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: colors.onPrimaryContainer,
                                ),
                              ),
                            ),
                            Icon(Icons.search_rounded, color: colors.primary),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // ---------------------------------------------- specialty chips
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: AppSpacing.screen,
              itemCount: SampleData.specialties.length,
              separatorBuilder: (context, index) =>
                  const SizedBox(width: AppSpacing.sm),
              itemBuilder: (context, index) {
                final specialty = SampleData.specialties[index];
                return ActionChip(
                  label: Text(specialty),
                  onPressed: () => widget.onBrowseDoctors(specialty),
                );
              },
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          // ---------------------------------------------- week schedule
          Container(
            margin: AppSpacing.screen,
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: colors.primaryContainer,
              borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(
                    left: AppSpacing.xs,
                    bottom: AppSpacing.sm,
                  ),
                  child: Text(
                    Formatters.monthYear(_selectedDay),
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: colors.onPrimaryContainer,
                    ),
                  ),
                ),
                Row(
                  children: [
                    for (final day in _week)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                          child: DateChip(
                            date: day,
                            isSelected: DateUtils.isSameDay(day, _selectedDay),
                            hasAppointment: _repo.upcomingOn(day).isNotEmpty,
                            onTap: () => setState(() => _selectedDay = day),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        DateUtils.isSameDay(_selectedDay, DateTime.now())
                            ? 'Today, ${Formatters.fullDate(_selectedDay)}'
                            : Formatters.fullDate(_selectedDay),
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: colors.primary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      // AnimatedSwitcher cross-fades when another day is picked.
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 250),
                        child: dayAppointments.isEmpty
                            ? Row(
                                key: ValueKey('empty-$_selectedDay'),
                                children: [
                                  Expanded(
                                    child: Text(
                                      'No check-ups on this day.',
                                      style: theme.textTheme.bodyMedium
                                          ?.copyWith(
                                            color: colors.onSurfaceVariant,
                                          ),
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: () => widget.onBrowseDoctors(),
                                    child: const Text('Book one'),
                                  ),
                                ],
                              )
                            : Column(
                                key: ValueKey('list-$_selectedDay'),
                                children: [
                                  for (final appointment in dayAppointments)
                                    Padding(
                                      padding: const EdgeInsets.only(
                                        bottom: AppSpacing.sm,
                                      ),
                                      child: AppointmentCard(
                                        appointment: appointment,
                                        onTap: widget.onOpenAppointments,
                                      ),
                                    ),
                                ],
                              ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          // ---------------------------------------------- top doctors
          Padding(
            padding: AppSpacing.screen,
            child: SectionHeader(
              title: 'Top-rated doctors',
              actionLabel: 'See all',
              onAction: () => widget.onBrowseDoctors(),
            ),
          ),
          for (final doctor in _topDoctors)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, AppSpacing.md),
              child: DoctorCard(
                doctor: doctor,
                onTap: () =>
                    _openAndRefresh(AppRoutes.doctorDetail, arguments: doctor),
                onFavoriteToggle: () => _toggleFavorite(doctor),
              ),
            ),

          // ---------------------------------------------- health center info
          Padding(
            padding: AppSpacing.screen,
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Row(
                  children: [
                    Image.asset(
                      'assets/images/onboarding_clinic.png',
                      width: 90,
                      excludeFromSemantics: true,
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${profile.barangay} Health Center',
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: colors.primary,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            'Open Monday to Saturday, 8:00 AM to 5:00 PM. '
                            'Bring your barangay ID and health record book.',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Small round shortcut button with a label under it.
class _Shortcut extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _Shortcut({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xs),
        child: Column(
          children: [
            Icon(icon, color: theme.colorScheme.primary),
            const SizedBox(height: 2),
            Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
