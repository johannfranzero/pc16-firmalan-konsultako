import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Row with a round icon, a title and a chevron. Used on the Profile and
/// Settings screens. Pass [trailing] to replace the chevron (e.g. a Switch).
class MenuTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;
  final bool isDestructive;

  const MenuTile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.onTap,
    this.trailing,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final accent = isDestructive ? colors.error : colors.primary;

    return ListTile(
      onTap: onTap,
      minTileHeight: 60,
      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
      leading: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: isDestructive
              ? colors.errorContainer
              : colors.primaryContainer,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: accent),
      ),
      title: Text(
        title,
        style: theme.textTheme.titleSmall?.copyWith(
          color: isDestructive ? colors.error : null,
        ),
      ),
      subtitle: subtitle == null ? null : Text(subtitle!),
      trailing:
          trailing ??
          (onTap == null
              ? null
              : Icon(Icons.chevron_right_rounded, color: accent)),
    );
  }
}
