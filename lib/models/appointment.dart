import 'doctor.dart';

/// The three tabs of the Appointments screen.
enum AppointmentStatus { upcoming, completed, cancelled }

/// A booked consultation between a patient and a [Doctor].
class Appointment {
  final String id;
  final Doctor doctor;
  String patientName;
  int patientAge;
  String patientGender;
  String contactNumber;
  String reason;
  DateTime dateTime;
  AppointmentStatus status;
  String? cancelReason;
  int? rating; // 1 to 5, set after the visit
  String? reviewComment;

  Appointment({
    required this.id,
    required this.doctor,
    required this.patientName,
    required this.patientAge,
    required this.patientGender,
    required this.contactNumber,
    required this.reason,
    required this.dateTime,
    this.status = AppointmentStatus.upcoming,
    this.cancelReason,
    this.rating,
    this.reviewComment,
  });

  bool get isUpcoming => status == AppointmentStatus.upcoming;
  bool get isReviewed => rating != null;

  /// Moves the appointment to the Cancelled tab.
  void cancel(String reason) {
    status = AppointmentStatus.cancelled;
    cancelReason = reason;
  }

  /// Moves a cancelled appointment back to Upcoming (used by "Undo").
  void restore() {
    status = AppointmentStatus.upcoming;
    cancelReason = null;
  }

  /// Marks the visit as done so the patient can leave a review.
  void complete() {
    status = AppointmentStatus.completed;
  }

  /// Saves the patient's rating and comment for this visit.
  void addReview(int stars, String comment) {
    rating = stars;
    reviewComment = comment;
  }

  /// Copies the editable fields from [other] (used after editing).
  void updateFrom(Appointment other) {
    patientName = other.patientName;
    patientAge = other.patientAge;
    patientGender = other.patientGender;
    contactNumber = other.contactNumber;
    reason = other.reason;
    dateTime = other.dateTime;
  }

  // ----- Saving to shared_preferences -----

  Map<String, dynamic> toJson() => {
        'id': id,
        'doctorId': doctor.id,
        'patientName': patientName,
        'patientAge': patientAge,
        'patientGender': patientGender,
        'contactNumber': contactNumber,
        'reason': reason,
        'dateTime': dateTime.toIso8601String(),
        'status': status.name,
        'cancelReason': cancelReason,
        'rating': rating,
        'reviewComment': reviewComment,
      };

  /// Rebuilds an appointment from JSON. [findDoctor] turns the saved
  /// doctor id back into the [Doctor] object.
  factory Appointment.fromJson(
    Map<String, dynamic> json,
    Doctor Function(String id) findDoctor,
  ) {
    return Appointment(
      id: json['id'] as String,
      doctor: findDoctor(json['doctorId'] as String),
      patientName: json['patientName'] as String,
      patientAge: json['patientAge'] as int,
      patientGender: json['patientGender'] as String,
      contactNumber: json['contactNumber'] as String,
      reason: json['reason'] as String,
      dateTime: DateTime.parse(json['dateTime'] as String),
      status: AppointmentStatus.values.byName(json['status'] as String),
      cancelReason: json['cancelReason'] as String?,
      rating: json['rating'] as int?,
      reviewComment: json['reviewComment'] as String?,
    );
  }
}
