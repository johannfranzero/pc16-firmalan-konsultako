import 'package:flutter/material.dart';

/// Round doctor photo. When [heroTag] is given, the photo flies between
/// screens with a Hero animation (R11).
class DoctorAvatar extends StatelessWidget {
  final String imagePath;
  final double size;
  final String? heroTag;
  final String? semanticLabel;

  const DoctorAvatar({
    super.key,
    required this.imagePath,
    this.size = 64,
    this.heroTag,
    this.semanticLabel,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final avatar = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: colors.primaryContainer,
        border: Border.all(color: colors.surface, width: size * 0.04),
      ),
      child: ClipOval(
        child: Image.asset(
          imagePath,
          fit: BoxFit.cover,
          semanticLabel: semanticLabel,
        ),
      ),
    );

    final tag = heroTag;
    return tag == null ? avatar : Hero(tag: tag, child: avatar);
  }
}
