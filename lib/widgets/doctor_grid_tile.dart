import 'package:flutter/material.dart';

import '../models/doctor.dart';
import '../theme/app_theme.dart';
import 'doctor_avatar.dart';
import 'favorite_button.dart';

/// Compact doctor tile for the Favorites grid.
///
/// Gestures: tap opens details, long press offers to book (R10).
class DoctorGridTile extends StatelessWidget {
  final Doctor doctor;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final VoidCallback onFavoriteToggle;

  const DoctorGridTile({
    super.key,
    required this.doctor,
    required this.onTap,
    required this.onLongPress,
    required this.onFavoriteToggle,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                children: [
                  const SizedBox(height: AppSpacing.sm),
                  DoctorAvatar(
                    imagePath: doctor.imagePath,
                    size: 84,
                    // Same tag as the details screen, so the photo flies
                    // from the grid to the details page.
                    heroTag: 'doctor-${doctor.id}',
                    semanticLabel: 'Photo of ${doctor.displayName}',
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Dr. ${doctor.name}',
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    doctor.specialty,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            Positioned(
              top: 0,
              right: 0,
              child: FavoriteButton(
                isFavorite: doctor.isFavorite,
                onPressed: onFavoriteToggle,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
