import 'package:flutter_test/flutter_test.dart';
import 'package:konsulta_ko/data/sample_data.dart';
import 'package:konsulta_ko/models/appointment.dart';
import 'package:konsulta_ko/models/user_profile.dart';

void main() {
  final doctors = SampleData.doctors();
  final doctor = doctors.first;

  Appointment makeAppointment() => Appointment(
    id: 'test',
    doctor: doctor,
    patientName: 'Juan Dela Cruz',
    patientAge: 34,
    patientGender: 'Male',
    contactNumber: '09171234567',
    reason: 'General check-up',
    dateTime: DateTime(2026, 12, 7, 9),
  );

  test('Doctor.toggleFavorite flips the flag', () {
    final d = SampleData.doctors().first;
    expect(d.isFavorite, isFalse);
    d.toggleFavorite();
    expect(d.isFavorite, isTrue);
  });

  test('Doctor.isAvailableOn follows the clinic days', () {
    // Dr. Villanueva holds clinic Mon, Wed, Fri. 7 Dec 2026 is a Monday.
    expect(doctor.isAvailableOn(DateTime(2026, 12, 7)), isTrue);
    expect(doctor.isAvailableOn(DateTime(2026, 12, 8)), isFalse);
    expect(doctor.scheduleLabel, 'Mon, Wed, Fri');
  });

  test('Appointment cancel and restore move it between tabs', () {
    final a = makeAppointment();
    a.cancel('I have a schedule clash');
    expect(a.status, AppointmentStatus.cancelled);
    expect(a.cancelReason, 'I have a schedule clash');
    a.restore();
    expect(a.status, AppointmentStatus.upcoming);
    expect(a.cancelReason, isNull);
  });

  test('Appointment survives a JSON round trip', () {
    final a = makeAppointment()
      ..complete()
      ..addReview(5, 'Very helpful');
    final copy = Appointment.fromJson(
      a.toJson(),
      (id) => doctors.firstWhere((d) => d.id == id),
    );
    expect(copy.doctor.id, doctor.id);
    expect(copy.status, AppointmentStatus.completed);
    expect(copy.rating, 5);
    expect(copy.dateTime, a.dateTime);
  });

  test('SampleData.combine reads 12-hour time labels', () {
    final day = DateTime(2026, 12, 7);
    expect(SampleData.combine(day, '9:30 AM'), DateTime(2026, 12, 7, 9, 30));
    expect(SampleData.combine(day, '1:00 PM'), DateTime(2026, 12, 7, 13));
    expect(SampleData.combine(day, '12:00 PM'), DateTime(2026, 12, 7, 12));
  });

  test('UserProfile initials and first name', () {
    const p = SampleData.defaultProfile;
    expect(p.initials, 'JC');
    expect(p.firstName, 'Juan');
    final updated = p.copyWith(fullName: 'Maria Santos');
    expect(updated.initials, 'MS');
    expect(UserProfile.fromJson(updated.toJson()).fullName, 'Maria Santos');
  });
}
