import 'package:flutter/material.dart';

import '../data/app_repository.dart';
import '../data/sample_data.dart';
import '../models/doctor.dart';
import '../routes/app_routes.dart';
import '../theme/app_theme.dart';
import '../widgets/doctor_card.dart';
import '../widgets/empty_state.dart';

/// How the doctor list is sorted.
enum DoctorSort { rating, name, experience }

/// Doctor list with search, specialty filter and sort.
class DoctorsScreen extends StatefulWidget {
  final String? initialSpecialty;

  const DoctorsScreen({super.key, this.initialSpecialty});

  @override
  State<DoctorsScreen> createState() => _DoctorsScreenState();
}

class _DoctorsScreenState extends State<DoctorsScreen> {
  final _repo = AppRepository.instance;
  final _searchController = TextEditingController();

  late bool _isLoading = !_repo.doctorsLoaded;
  late String? _specialty = widget.initialSpecialty;
  String _query = '';
  DoctorSort _sort = DoctorSort.rating;

  @override
  void initState() {
    super.initState();
    if (_isLoading) _loadDoctors();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// Simulated network load (R12): shows a spinner until it finishes.
  Future<void> _loadDoctors() async {
    await _repo.fetchDoctors();
    if (mounted) setState(() => _isLoading = false);
  }

  /// The doctors that match the search text and the chosen specialty,
  /// in the chosen order.
  List<Doctor> get _visibleDoctors {
    final query = _query.trim().toLowerCase();
    final list = _repo.doctors.where((d) {
      final matchesSpecialty = _specialty == null || d.specialty == _specialty;
      final matchesQuery =
          query.isEmpty ||
          d.name.toLowerCase().contains(query) ||
          d.specialty.toLowerCase().contains(query);
      return matchesSpecialty && matchesQuery;
    }).toList();

    switch (_sort) {
      case DoctorSort.rating:
        list.sort((a, b) => b.rating.compareTo(a.rating));
      case DoctorSort.name:
        list.sort((a, b) => a.name.compareTo(b.name));
      case DoctorSort.experience:
        list.sort((a, b) => b.experienceYears.compareTo(a.experienceYears));
    }
    return list;
  }

  void _clearFilters() {
    setState(() {
      _searchController.clear();
      _query = '';
      _specialty = null;
    });
  }

  void _toggleFavorite(Doctor doctor) {
    setState(() => _repo.toggleFavorite(doctor));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            doctor.isFavorite
                ? 'Dr. ${doctor.name} added to favorites'
                : 'Dr. ${doctor.name} removed from favorites',
          ),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  Future<void> _openDoctor(Doctor doctor) async {
    await Navigator.pushNamed(
      context,
      AppRoutes.doctorDetail,
      arguments: doctor,
    );
    // The favorite may have changed on the details screen.
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final doctors = _visibleDoctors;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Doctors'),
        automaticallyImplyLeading: false,
        actions: [
          PopupMenuButton<DoctorSort>(
            tooltip: 'Sort doctors',
            icon: const Icon(Icons.sort_rounded),
            initialValue: _sort,
            onSelected: (value) => setState(() => _sort = value),
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: DoctorSort.rating,
                child: Text('Highest rating'),
              ),
              PopupMenuItem(
                value: DoctorSort.name,
                child: Text('Name (A to Z)'),
              ),
              PopupMenuItem(
                value: DoctorSort.experience,
                child: Text('Most experience'),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // ---------------------------------------------- search box
          Padding(
            padding: AppSpacing.screen,
            child: TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _query = value),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search by name or specialty',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear search',
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => setState(() {
                          _searchController.clear();
                          _query = '';
                        }),
                      ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // ---------------------------------------------- specialty filter
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: AppSpacing.screen,
              children: [
                for (final specialty in [null, ...SampleData.specialties])
                  Padding(
                    padding: const EdgeInsets.only(right: AppSpacing.sm),
                    child: ChoiceChip(
                      label: Text(specialty ?? 'All'),
                      selected: _specialty == specialty,
                      onSelected: (_) => setState(() => _specialty = specialty),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              20,
              AppSpacing.sm,
              20,
              AppSpacing.sm,
            ),
            child: Row(
              children: [
                Icon(
                  Icons.touch_app_outlined,
                  size: 16,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    'Tip: double-tap a card to add it to your favorites.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ---------------------------------------------- list
          Expanded(child: _buildList(doctors)),
        ],
      ),
    );
  }

  Widget _buildList(List<Doctor> doctors) {
    if (_isLoading) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Loading doctors...',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      );
    }

    if (doctors.isEmpty) {
      return EmptyState(
        imagePath: 'assets/images/empty_search.png',
        title: 'No doctors found',
        message: 'Try another name, or choose a different specialty.',
        actionLabel: 'Clear filters',
        onAction: _clearFilters,
      );
    }

    // Pull down to reload the list (simulated).
    return RefreshIndicator(
      onRefresh: _loadDoctors,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, AppSpacing.xl),
        itemCount: doctors.length,
        itemBuilder: (context, index) {
          final doctor = doctors[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: DoctorCard(
              doctor: doctor,
              onTap: () => _openDoctor(doctor),
              onFavoriteToggle: () => _toggleFavorite(doctor),
            ),
          );
        },
      ),
    );
  }
}
