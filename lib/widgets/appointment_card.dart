import 'package:flutter/material.dart';

import '../models/appointment.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import 'doctor_avatar.dart';
import 'rating_stars.dart';

/// One booking, shown on the Home screen and in the Appointments tabs.
class AppointmentCard extends StatelessWidget {
  final Appointment appointment;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  /// Buttons shown at the bottom (e.g. "Add Review", "Book Again").
  final List<Widget> actions;

  const AppointmentCard({
    super.key,
    required this.appointment,
    this.onTap,
    this.onLongPress,
    this.actions = const [],
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final doctor = appointment.doctor;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  DoctorAvatar(imagePath: doctor.imagePath, size: 56),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          doctor.displayName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: colors.primary,
                          ),
                        ),
                        Text(
                          doctor.specialty,
                          style: theme.textTheme.bodySmall,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          'For ${appointment.patientName}',
                          style: theme.textTheme.labelMedium,
                        ),
                      ],
                    ),
                  ),
                  _StatusChip(status: appointment.status),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  _InfoPill(
                    icon: Icons.calendar_month_rounded,
                    text: Formatters.fullDate(appointment.dateTime),
                  ),
                  _InfoPill(
                    icon: Icons.schedule_rounded,
                    text: Formatters.time(appointment.dateTime),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                appointment.reason,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              if (appointment.status == AppointmentStatus.cancelled &&
                  appointment.cancelReason != null) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Reason: ${appointment.cancelReason}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.error,
                  ),
                ),
              ],
              if (appointment.isReviewed) ...[
                const SizedBox(height: AppSpacing.sm),
                RatingStars(rating: appointment.rating!, size: 18),
              ],
              if (actions.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    for (var i = 0; i < actions.length; i++) ...[
                      if (i > 0) const SizedBox(width: AppSpacing.sm),
                      Expanded(child: actions[i]),
                    ],
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  final IconData icon;
  final String text;

  const _InfoPill({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs + 2,
      ),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: theme.colorScheme.primary),
          const SizedBox(width: AppSpacing.xs),
          Text(text, style: theme.textTheme.labelMedium),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final AppointmentStatus status;

  const _StatusChip({required this.status});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final (label, background, foreground) = switch (status) {
      AppointmentStatus.upcoming => (
        'Upcoming',
        colors.primary,
        colors.onPrimary,
      ),
      AppointmentStatus.completed => (
        'Done',
        colors.primaryContainer,
        colors.onPrimaryContainer,
      ),
      AppointmentStatus.cancelled => (
        'Cancelled',
        colors.errorContainer,
        colors.onErrorContainer,
      ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelSmall?.copyWith(color: foreground),
      ),
    );
  }
}
