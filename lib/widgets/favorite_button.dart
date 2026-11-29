import 'package:flutter/material.dart';

/// Heart icon that pops when it changes between filled and outlined
/// (AnimatedSwitcher + ScaleTransition, R11).
class FavoriteButton extends StatelessWidget {
  final bool isFavorite;
  final VoidCallback onPressed;
  final double size;

  const FavoriteButton({
    super.key,
    required this.isFavorite,
    required this.onPressed,
    this.size = 22,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return IconButton(
      onPressed: onPressed,
      tooltip: isFavorite ? 'Remove from favorites' : 'Add to favorites',
      icon: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        transitionBuilder: (child, animation) =>
            ScaleTransition(scale: animation, child: child),
        child: Icon(
          isFavorite ? Icons.favorite : Icons.favorite_border,
          // The key tells AnimatedSwitcher the icon really changed.
          key: ValueKey(isFavorite),
          size: size,
          color: colors.primary,
        ),
      ),
    );
  }
}
