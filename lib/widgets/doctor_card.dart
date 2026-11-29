import 'package:flutter/material.dart';

import '../models/doctor.dart';
import '../theme/app_theme.dart';
import 'doctor_avatar.dart';
import 'favorite_button.dart';
import 'stat_badge.dart';

/// Doctor row used on the Home and Doctors screens.
///
/// Gestures: tap opens the details, double-tap toggles favorite (R10).
class DoctorCard extends StatelessWidget {
  final Doctor doctor;
  final VoidCallback onTap;
  final VoidCallback onFavoriteToggle;

  /// Different screens use different prefixes so two cards for the same
  /// doctor never share a Hero tag.
  final String heroPrefix;

  const DoctorCard({
    super.key,
    required this.doctor,
    required this.onTap,
    required this.onFavoriteToggle,
    this.heroPrefix = 'doctor',
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        onDoubleTap: onFavoriteToggle,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              DoctorAvatar(
                imagePath: doctor.imagePath,
                size: 76,
                heroTag: '$heroPrefix-${doctor.id}',
                semanticLabel: 'Photo of ${doctor.displayName}',
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.sm,
                      ),
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                      ),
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
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Row(
                      children: [
                        StatBadge(
                          icon: Icons.star_rounded,
                          label: doctor.rating.toStringAsFixed(1),
                          semanticLabel: 'Rating ${doctor.rating}',
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        StatBadge(
                          icon: Icons.chat_bubble_outline_rounded,
                          label: '${doctor.reviewCount}',
                          semanticLabel: '${doctor.reviewCount} reviews',
                        ),
                        const Spacer(),
                        FavoriteButton(
                          isFavorite: doctor.isFavorite,
                          onPressed: onFavoriteToggle,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
