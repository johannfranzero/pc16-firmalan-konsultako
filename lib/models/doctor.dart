/// A doctor who holds consultations at the barangay health center.
///
/// Related model: every [Appointment] points to one [Doctor].
class Doctor {
  final String id;
  final String name;
  final String title; // e.g. "M.D.", "M.D., FPPS"
  final String specialty;
  final String about;
  final String imagePath;
  final int experienceYears;
  final int patientsServed;
  final double rating;
  final int reviewCount;

  /// Days the doctor holds clinic, using [DateTime.weekday] (1 = Monday).
  final List<int> availableDays;

  /// Time slots the doctor accepts, e.g. "9:00 AM".
  final List<String> timeSlots;

  /// The only field that changes while the app runs.
  bool isFavorite;

  Doctor({
    required this.id,
    required this.name,
    required this.title,
    required this.specialty,
    required this.about,
    required this.imagePath,
    required this.experienceYears,
    required this.patientsServed,
    required this.rating,
    required this.reviewCount,
    required this.availableDays,
    required this.timeSlots,
    this.isFavorite = false,
  });

  /// Full name with the title, e.g. "Dr. Ana Santos, M.D.".
  String get displayName => 'Dr. $name, $title';

  /// Flips the favorite flag. Called when the user taps the heart
  /// or double-taps a doctor card.
  void toggleFavorite() {
    isFavorite = !isFavorite;
  }

  /// True if the doctor holds clinic on the weekday of [date].
  bool isAvailableOn(DateTime date) => availableDays.contains(date.weekday);

  /// Short readable schedule, e.g. "Mon, Wed, Fri".
  String get scheduleLabel {
    const names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final sorted = [...availableDays]..sort();
    return sorted.map((d) => names[d - 1]).join(', ');
  }
}
