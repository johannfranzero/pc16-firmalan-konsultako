import 'package:flutter/material.dart';

import '../data/app_repository.dart';
import '../models/appointment.dart';
import '../models/doctor.dart';
import '../routes/app_routes.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/doctor_avatar.dart';
import '../widgets/favorite_button.dart';
import '../widgets/primary_button.dart';
import '../widgets/section_header.dart';
import 'book_appointment_screen.dart';

/// Shows one doctor. Receives the [Doctor] object from the previous
/// screen through its constructor (R7).
class DoctorDetailScreen extends StatefulWidget {
  final Doctor doctor;

  const DoctorDetailScreen({super.key, required this.doctor});

  @override
  State<DoctorDetailScreen> createState() => _DoctorDetailScreenState();
}

class _DoctorDetailScreenState extends State<DoctorDetailScreen> {
  final _repo = AppRepository.instance;

  Doctor get _doctor => widget.doctor;

  void _toggleFavorite() {
    setState(() => _repo.toggleFavorite(_doctor));
  }

  /// Opens the booking form and waits for it to return the new
  /// appointment (R7: a screen returning a result).
  Future<void> _book() async {
    final result = await Navigator.pushNamed(
      context,
      AppRoutes.bookAppointment,
      arguments: BookAppointmentArgs(doctor: _doctor),
    );
    if (!mounted || result is! Appointment) return;

    setState(() => _repo.addAppointment(result));
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.check_circle_rounded, size: 48),
        title: const Text('Appointment booked!'),
        content: Text(
          'See ${_doctor.displayName} on ${Formatters.fullDate(result.dateTime)} '
          'at ${Formatters.time(result.dateTime)}. Please arrive 15 minutes early.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Doctor Info'),
        actions: [
          FavoriteButton(
            isFavorite: _doctor.isFavorite,
            onPressed: _toggleFavorite,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, AppSpacing.xl),
        children: [
          // ---------------------------------------------- header card
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: colors.primaryContainer,
              borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    DoctorAvatar(
                      imagePath: _doctor.imagePath,
                      size: 112,
                      heroTag: 'doctor-${_doctor.id}',
                      semanticLabel: 'Photo of ${_doctor.displayName}',
                    ),
                    const SizedBox(width: AppSpacing.lg),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _HeaderPill(
                            icon: Icons.workspace_premium_outlined,
                            text: '${_doctor.experienceYears} years experience',
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          _HeaderPill(
                            icon: Icons.event_available_outlined,
                            text: _doctor.scheduleLabel,
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          _HeaderPill(
                            icon: Icons.schedule_rounded,
                            text:
                                '${_doctor.timeSlots.first} – ${_doctor.timeSlots.last}',
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  ),
                  child: Column(
                    children: [
                      Text(
                        _doctor.displayName,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: colors.primary,
                        ),
                      ),
                      Text(
                        _doctor.specialty,
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    _Stat(
                      value: _doctor.rating.toStringAsFixed(1),
                      label: 'Rating',
                    ),
                    _Stat(value: '${_doctor.reviewCount}', label: 'Reviews'),
                    _Stat(
                      value: Formatters.compact(_doctor.patientsServed),
                      label: 'Patients',
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          // ---------------------------------------------- about
          const SectionHeader(title: 'About'),
          Text(_doctor.about, style: theme.textTheme.bodyMedium),
          const SizedBox(height: AppSpacing.lg),

          // ---------------------------------------------- schedule
          const SectionHeader(title: 'Clinic hours'),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final slot in _doctor.timeSlots) Chip(label: Text(slot)),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Clinic days: ${_doctor.scheduleLabel}',
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(
          20,
          AppSpacing.sm,
          20,
          AppSpacing.lg,
        ),
        child: PrimaryButton(
          label: 'Book Appointment',
          icon: Icons.calendar_month_rounded,
          onPressed: _book,
        ),
      ),
    );
  }
}

class _HeaderPill extends StatelessWidget {
  final IconData icon;
  final String text;

  const _HeaderPill({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: theme.colorScheme.onPrimary),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String value;
  final String label;

  const _Stat({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: theme.textTheme.titleLarge?.copyWith(
              color: theme.colorScheme.onPrimaryContainer,
            ),
          ),
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onPrimaryContainer,
            ),
          ),
        ],
      ),
    );
  }
}
