import 'package:flutter/material.dart';

import '../data/app_repository.dart';
import '../models/appointment.dart';
import '../models/doctor.dart';
import '../routes/app_routes.dart';
import '../theme/app_theme.dart';
import '../widgets/doctor_grid_tile.dart';
import '../widgets/empty_state.dart';
import 'book_appointment_screen.dart';

/// Grid of the user's favorite doctors (GridView.builder, R5).
///
/// Returns `true` to the previous screen when the user taps
/// "Browse doctors" on the empty state.
class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  final _repo = AppRepository.instance;

  void _remove(Doctor doctor) {
    setState(() => _repo.toggleFavorite(doctor));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Dr. ${doctor.name} removed from favorites'),
          persist: false,
          duration: const Duration(seconds: 4),
          action: SnackBarAction(
            label: 'Undo',
            // The snackbar can outlive this screen: change the data first,
            // then redraw only if the screen is still open.
            onPressed: () {
              if (!doctor.isFavorite) _repo.toggleFavorite(doctor);
              if (mounted) setState(() {});
            },
          ),
        ),
      );
  }

  Future<void> _open(Doctor doctor) async {
    await Navigator.pushNamed(
      context,
      AppRoutes.doctorDetail,
      arguments: doctor,
    );
    if (mounted) setState(() {});
  }

  Future<void> _book(Doctor doctor) async {
    final result = await Navigator.pushNamed(
      context,
      AppRoutes.bookAppointment,
      arguments: BookAppointmentArgs(doctor: doctor),
    );
    if (!mounted || result is! Appointment) return;
    setState(() => _repo.addAppointment(result));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Appointment booked with Dr. ${doctor.name}')),
    );
  }

  /// Long-press menu for a tile.
  Future<void> _showOptions(Doctor doctor) async {
    final choice = await showModalBottomSheet<String>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.calendar_month_rounded),
              title: Text('Book with Dr. ${doctor.name}'),
              onTap: () => Navigator.pop(context, 'book'),
            ),
            ListTile(
              leading: const Icon(Icons.heart_broken_outlined),
              title: const Text('Remove from favorites'),
              onTap: () => Navigator.pop(context, 'remove'),
            ),
          ],
        ),
      ),
    );
    if (!mounted) return;
    if (choice == 'book') await _book(doctor);
    if (choice == 'remove') _remove(doctor);
  }

  @override
  Widget build(BuildContext context) {
    final favorites = _repo.favoriteDoctors;

    return Scaffold(
      appBar: AppBar(title: const Text('Favorite Doctors')),
      body: favorites.isEmpty
          ? EmptyState(
              imagePath: 'assets/images/empty_favorites.png',
              title: 'No favorites yet',
              message:
                  'Tap the heart on a doctor, or double-tap their card, '
                  'to keep them here for quick booking.',
              actionLabel: 'Browse doctors',
              onAction: () => Navigator.pop(context, true),
            )
          : GridView.builder(
              padding: const EdgeInsets.fromLTRB(
                20,
                AppSpacing.sm,
                20,
                AppSpacing.xl,
              ),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 220,
                mainAxisSpacing: AppSpacing.md,
                crossAxisSpacing: AppSpacing.md,
                mainAxisExtent: 210,
              ),
              itemCount: favorites.length,
              itemBuilder: (context, index) {
                final doctor = favorites[index];
                return DoctorGridTile(
                  doctor: doctor,
                  onTap: () => _open(doctor),
                  onLongPress: () => _showOptions(doctor),
                  onFavoriteToggle: () => _remove(doctor),
                );
              },
            ),
    );
  }
}
