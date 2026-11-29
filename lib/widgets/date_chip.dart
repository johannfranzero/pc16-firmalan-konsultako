import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../utils/formatters.dart';

/// One day in the Home screen's week strip. The selected day grows and
/// turns blue with an AnimatedContainer (R11).
class DateChip extends StatelessWidget {
  final DateTime date;
  final bool isSelected;
  final bool hasAppointment;
  final VoidCallback onTap;

  const DateChip({
    super.key,
    required this.date,
    required this.isSelected,
    required this.hasAppointment,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final foreground = isSelected ? colors.onPrimary : colors.primary;

    return Semantics(
      button: true,
      selected: isSelected,
      label: '${Formatters.fullDate(date)}'
          '${hasAppointment ? ', has appointment' : ''}',
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
          width: 48,
          padding: EdgeInsets.symmetric(
            vertical: isSelected ? AppSpacing.md : AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: isSelected ? colors.primary : colors.surface,
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${date.day}',
                style: theme.textTheme.titleLarge?.copyWith(color: foreground),
              ),
              Text(
                Formatters.weekdayShort(date),
                style: theme.textTheme.labelSmall?.copyWith(color: foreground),
              ),
              const SizedBox(height: AppSpacing.xs),
              // Dot under days that have a booking.
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: hasAppointment ? foreground : Colors.transparent,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
