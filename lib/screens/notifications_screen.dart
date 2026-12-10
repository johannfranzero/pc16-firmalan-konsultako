import 'package:flutter/material.dart';

import '../data/app_repository.dart';
import '../models/app_notification.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/notification_tile.dart';

/// Reminders, booking updates and health tips. Swipe either way to
/// remove one; tap to mark it as read.
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final _repo = AppRepository.instance;

  /// Hides the kinds of notifications turned off in Settings.
  List<AppNotification> get _visible => _repo.notifications.where((n) {
    final hiddenReminder =
        n.type == NotificationType.reminder && !_repo.remindersEnabled;
    final hiddenTip =
        n.type == NotificationType.healthTip && !_repo.healthTipsEnabled;
    return !hiddenReminder && !hiddenTip;
  }).toList();

  void _remove(AppNotification notification) {
    final index = _repo.notifications.indexOf(notification);
    setState(() => _repo.removeNotification(notification));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text('Notification removed'),
          persist: false,
          duration: const Duration(seconds: 4),
          action: SnackBarAction(
            label: 'Undo',
            // The snackbar can outlive this screen: change the data first,
            // then redraw only if the screen is still open.
            onPressed: () {
              final at = index.clamp(0, _repo.notifications.length);
              _repo.insertNotification(at, notification);
              if (mounted) setState(() {});
            },
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final items = _visible;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          TextButton(
            onPressed: _repo.unreadCount == 0
                ? null
                : () => setState(_repo.markAllNotificationsRead),
            child: const Text('Mark all read'),
          ),
        ],
      ),
      body: items.isEmpty
          ? const EmptyState(
              imagePath: 'assets/images/empty_notifications.png',
              title: 'You are all caught up',
              message:
                  'Booking updates, reminders and health tips will appear here.',
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(
                20,
                AppSpacing.sm,
                20,
                AppSpacing.xl,
              ),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final notification = items[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: Dismissible(
                    key: ValueKey(notification.id),
                    background: _SwipeBackground(
                      alignment: Alignment.centerLeft,
                      color: colors.error,
                      iconColor: colors.onError,
                    ),
                    secondaryBackground: _SwipeBackground(
                      alignment: Alignment.centerRight,
                      color: colors.error,
                      iconColor: colors.onError,
                    ),
                    onDismissed: (direction) => _remove(notification),
                    child: NotificationTile(
                      notification: notification,
                      onTap: () => setState(
                        () => _repo.markNotificationRead(notification),
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}

class _SwipeBackground extends StatelessWidget {
  final Alignment alignment;
  final Color color;
  final Color iconColor;

  const _SwipeBackground({
    required this.alignment,
    required this.color,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      child: Icon(Icons.delete_outline_rounded, color: iconColor),
    );
  }
}
