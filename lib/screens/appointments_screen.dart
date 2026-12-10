import 'package:flutter/material.dart';

import '../data/app_repository.dart';
import '../models/appointment.dart';
import '../models/doctor.dart';
import '../routes/app_routes.dart';
import '../theme/app_theme.dart';
import '../widgets/appointment_card.dart';
import '../widgets/empty_state.dart';
import 'book_appointment_screen.dart';
import 'review_screen.dart';

/// All bookings in three tabs: Upcoming, Completed and Cancelled.
///
/// Gestures (R10):
/// * swipe an upcoming card left to cancel it,
/// * swipe a completed or cancelled card left to delete it,
/// * long-press any card for more options.
class AppointmentsScreen extends StatefulWidget {
  final void Function([String? specialty]) onFindDoctor;

  const AppointmentsScreen({super.key, required this.onFindDoctor});

  @override
  State<AppointmentsScreen> createState() => _AppointmentsScreenState();
}

class _AppointmentsScreenState extends State<AppointmentsScreen> {
  final _repo = AppRepository.instance;

  /// Cancel reasons picked during a swipe, used in onDismissed.
  final Map<String, String> _pendingCancelReasons = {};

  // ------------------------------------------------------------ actions

  void _showSnack(String message, {VoidCallback? onUndo}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          // Snackbars with an action stay forever by default; let this
          // one close by itself after 4 seconds.
          persist: false,
          duration: const Duration(seconds: 4),
          action: onUndo == null
              ? null
              : SnackBarAction(label: 'Undo', onPressed: onUndo),
        ),
      );
  }

  /// Opens the Cancel screen and returns the reason, or null if the
  /// user backed out.
  Future<String?> _askCancelReason(Appointment appointment) async {
    final result = await Navigator.pushNamed(
      context,
      AppRoutes.cancelAppointment,
      arguments: appointment,
    );
    return result is String ? result : null;
  }

  Future<void> _cancelWithForm(Appointment appointment) async {
    final reason = await _askCancelReason(appointment);
    if (!mounted || reason == null) return;
    _cancel(appointment, reason);
  }

  void _cancel(Appointment appointment, String reason) {
    setState(() => _repo.cancelAppointment(appointment, reason));
    _showSnack(
      'Appointment cancelled',
      onUndo: () => _undo(() => _repo.restoreAppointment(appointment)),
    );
  }

  void _delete(Appointment appointment) {
    setState(() => _repo.deleteAppointment(appointment));
    _showSnack(
      'Appointment removed from history',
      onUndo: () => _undo(() => _repo.insertAppointment(appointment)),
    );
  }

  /// Runs an Undo. The snackbar can outlive this screen (for example
  /// after switching tabs), so the data is changed first and the screen
  /// is only redrawn if it is still open.
  void _undo(VoidCallback change) {
    change();
    if (mounted) setState(() {});
  }

  void _markCompleted(Appointment appointment) {
    setState(() => _repo.completeAppointment(appointment));
    _showSnack('Marked as completed. You can now leave a review.');
  }

  /// Opens the booking form in edit mode and saves what it returns.
  Future<void> _edit(Appointment appointment) async {
    final result = await Navigator.pushNamed(
      context,
      AppRoutes.bookAppointment,
      arguments: BookAppointmentArgs(
        doctor: appointment.doctor,
        existing: appointment,
      ),
    );
    if (!mounted || result is! Appointment) return;
    setState(() => _repo.updateAppointment(appointment, result));
    _showSnack('Appointment updated');
  }

  /// Books the same doctor again (from Completed or Cancelled).
  Future<void> _bookAgain(Doctor doctor) async {
    final result = await Navigator.pushNamed(
      context,
      AppRoutes.bookAppointment,
      arguments: BookAppointmentArgs(doctor: doctor),
    );
    if (!mounted || result is! Appointment) return;
    setState(() => _repo.addAppointment(result));
    _showSnack('New appointment booked with Dr. ${doctor.name}');
  }

  Future<void> _review(Appointment appointment) async {
    final result = await Navigator.pushNamed(
      context,
      AppRoutes.review,
      arguments: appointment,
    );
    if (!mounted || result is! ReviewResult) return;
    setState(
      () => _repo.reviewAppointment(appointment, result.stars, result.comment),
    );
    _showSnack('Thank you for your review!');
  }

  /// Long-press menu.
  Future<void> _showOptions(Appointment appointment) async {
    final upcoming = appointment.isUpcoming;
    final choice = await showModalBottomSheet<String>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (upcoming) ...[
              ListTile(
                leading: const Icon(Icons.edit_calendar_outlined),
                title: const Text('Edit or reschedule'),
                onTap: () => Navigator.pop(context, 'edit'),
              ),
              ListTile(
                leading: const Icon(Icons.task_alt_rounded),
                title: const Text('Mark as completed'),
                onTap: () => Navigator.pop(context, 'complete'),
              ),
              ListTile(
                leading: const Icon(Icons.event_busy_outlined),
                title: const Text('Cancel appointment'),
                onTap: () => Navigator.pop(context, 'cancel'),
              ),
            ] else ...[
              ListTile(
                leading: const Icon(Icons.replay_rounded),
                title: const Text('Book this doctor again'),
                onTap: () => Navigator.pop(context, 'again'),
              ),
              ListTile(
                leading: const Icon(Icons.delete_outline_rounded),
                title: const Text('Remove from history'),
                onTap: () => Navigator.pop(context, 'delete'),
              ),
            ],
            ListTile(
              leading: const Icon(Icons.person_search_outlined),
              title: const Text('View doctor'),
              onTap: () => Navigator.pop(context, 'doctor'),
            ),
          ],
        ),
      ),
    );
    if (!mounted || choice == null) return;

    switch (choice) {
      case 'edit':
        await _edit(appointment);
      case 'complete':
        _markCompleted(appointment);
      case 'cancel':
        await _cancelWithForm(appointment);
      case 'again':
        await _bookAgain(appointment.doctor);
      case 'delete':
        _delete(appointment);
      case 'doctor':
        await Navigator.pushNamed(
          context,
          AppRoutes.doctorDetail,
          arguments: appointment.doctor,
        );
        if (mounted) setState(() {});
    }
  }

  // ------------------------------------------------------------ build

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('All Appointments'),
          automaticallyImplyLeading: false,
          bottom: const PreferredSize(
            preferredSize: Size.fromHeight(52),
            child: Padding(
              padding: EdgeInsets.fromLTRB(20, 0, 20, AppSpacing.sm),
              child: TabBar(
                tabs: [
                  Tab(text: 'Upcoming', height: 38),
                  Tab(text: 'Completed', height: 38),
                  Tab(text: 'Cancelled', height: 38),
                ],
              ),
            ),
          ),
        ),
        body: TabBarView(
          children: [
            _buildList(AppointmentStatus.upcoming),
            _buildList(AppointmentStatus.completed),
            _buildList(AppointmentStatus.cancelled),
          ],
        ),
      ),
    );
  }

  Widget _buildList(AppointmentStatus status) {
    final items = _repo.appointmentsWithStatus(status);

    if (items.isEmpty) {
      final (title, message) = switch (status) {
        AppointmentStatus.upcoming => (
          'No upcoming check-ups',
          'Book a visit with a health center doctor and it will show here.',
        ),
        AppointmentStatus.completed => (
          'No completed visits yet',
          'After your check-up, mark it as completed to leave a review.',
        ),
        AppointmentStatus.cancelled => (
          'Nothing cancelled',
          'Appointments you cancel will be listed here.',
        ),
      };
      return EmptyState(
        imagePath: 'assets/images/empty_appointments.png',
        title: title,
        message: message,
        actionLabel: status == AppointmentStatus.upcoming
            ? 'Find a doctor'
            : null,
        onAction: status == AppointmentStatus.upcoming
            ? () => widget.onFindDoctor()
            : null,
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, AppSpacing.md, 20, AppSpacing.xl),
      itemCount: items.length + 1,
      itemBuilder: (context, index) {
        // First row: a hint about the gestures.
        if (index == 0) return _GestureHint(status: status);
        final appointment = items[index - 1];
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.md),
          child: _buildDismissible(appointment),
        );
      },
    );
  }

  Widget _buildDismissible(Appointment appointment) {
    final colors = Theme.of(context).colorScheme;
    final upcoming = appointment.isUpcoming;

    return Dismissible(
      key: ValueKey(appointment.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
        decoration: BoxDecoration(
          color: colors.error,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              upcoming
                  ? Icons.event_busy_rounded
                  : Icons.delete_outline_rounded,
              color: colors.onError,
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              upcoming ? 'Cancel' : 'Delete',
              style: Theme.of(
                context,
              ).textTheme.labelLarge?.copyWith(color: colors.onError),
            ),
          ],
        ),
      ),
      // Upcoming: ask for a reason first. If the user backs out of the
      // Cancel screen, the card slides back.
      confirmDismiss: (direction) async {
        if (!upcoming) return true;
        final reason = await _askCancelReason(appointment);
        if (reason == null) return false;
        _pendingCancelReasons[appointment.id] = reason;
        return true;
      },
      onDismissed: (direction) {
        if (upcoming) {
          _cancel(appointment, _pendingCancelReasons.remove(appointment.id)!);
        } else {
          _delete(appointment);
        }
      },
      child: AppointmentCard(
        appointment: appointment,
        onLongPress: () => _showOptions(appointment),
        onTap: () => _showOptions(appointment),
        actions: _cardActions(appointment),
      ),
    );
  }

  List<Widget> _cardActions(Appointment appointment) {
    switch (appointment.status) {
      case AppointmentStatus.upcoming:
        return [
          OutlinedButton(
            onPressed: () => _cancelWithForm(appointment),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => _edit(appointment),
            child: const Text('Reschedule'),
          ),
        ];
      case AppointmentStatus.completed:
        return [
          OutlinedButton(
            onPressed: () => _bookAgain(appointment.doctor),
            child: const Text('Re-Book'),
          ),
          FilledButton(
            onPressed: () => _review(appointment),
            child: Text(appointment.isReviewed ? 'Edit Review' : 'Add Review'),
          ),
        ];
      case AppointmentStatus.cancelled:
        return [
          FilledButton(
            onPressed: () => _bookAgain(appointment.doctor),
            child: const Text('Book Again'),
          ),
        ];
    }
  }
}

class _GestureHint extends StatelessWidget {
  final AppointmentStatus status;

  const _GestureHint({required this.status});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = status == AppointmentStatus.upcoming
        ? 'Swipe left to cancel. Long-press for more options.'
        : 'Swipe left to remove. Long-press for more options.';
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Row(
        children: [
          Icon(
            Icons.swipe_left_outlined,
            size: 16,
            color: theme.colorScheme.primary,
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
