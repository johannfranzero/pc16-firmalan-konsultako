import 'package:flutter/material.dart';

/// Row of five stars. Read-only by default; pass [onChanged] to let the
/// user tap a star to pick a rating (used on the Review screen).
class RatingStars extends StatelessWidget {
  final int rating;
  final double size;
  final ValueChanged<int>? onChanged;

  const RatingStars({
    super.key,
    required this.rating,
    this.size = 24,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    final interactive = onChanged != null;

    return Semantics(
      label: 'Rating $rating out of 5',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(5, (index) {
          final star = index + 1;
          final icon = Icon(
            star <= rating ? Icons.star_rounded : Icons.star_outline_rounded,
            size: size,
            color: color,
          );
          if (!interactive) return icon;
          return IconButton(
            onPressed: () => onChanged!(star),
            tooltip: '$star star${star == 1 ? '' : 's'}',
            icon: icon,
          );
        }),
      ),
    );
  }
}
