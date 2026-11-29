import '../models/app_notification.dart';
import '../models/appointment.dart';
import '../models/doctor.dart';
import '../models/user_profile.dart';

/// Hard-coded sample data. The app has no server, so this is what a
/// first-time user sees. All names are fictional.
class SampleData {
  SampleData._();

  /// The demo account accepted by the (simulated) login screen.
  static const demoEmail = 'juan@konsultako.ph';
  static const demoPassword = 'Konsulta123';

  static const defaultProfile = UserProfile(
    fullName: 'Juan Dela Cruz',
    email: demoEmail,
    phone: '09171234567',
    barangay: 'Brgy. San Isidro',
  );

  static const specialties = [
    'Family Medicine',
    'Pediatrics',
    'OB-GYN',
    'Internal Medicine',
    'Dentistry',
    'Dermatology',
  ];

  static const genders = ['Female', 'Male', 'Other'];

  static const cancelReasons = [
    'I have a schedule clash',
    'I am not available on this date',
    'I want to book another doctor',
    'I already feel better',
    'Other',
  ];

  static List<Doctor> doctors() => [
        Doctor(
          id: 'd1',
          name: 'Marco Villanueva',
          title: 'M.D.',
          specialty: 'Family Medicine',
          about:
              'Dr. Villanueva has served the barangay health center for over a '
              'decade. He handles general check-ups, fever, cough and colds, '
              'blood pressure monitoring and referrals to the district hospital.',
          imagePath: 'assets/images/doctor_1.png',
          experienceYears: 12,
          patientsServed: 2400,
          rating: 4.9,
          reviewCount: 186,
          availableDays: [1, 3, 5],
          timeSlots: ['8:00 AM', '9:00 AM', '10:00 AM', '1:00 PM', '2:00 PM'],
        ),
        Doctor(
          id: 'd2',
          name: 'Ana Liza Santos',
          title: 'M.D., FPPS',
          specialty: 'Pediatrics',
          about:
              'Dr. Santos takes care of infants and children up to 18 years old. '
              'She runs the weekly immunization schedule and well-baby check-ups, '
              'and gives advice on nutrition and growth.',
          imagePath: 'assets/images/doctor_2.png',
          experienceYears: 9,
          patientsServed: 1850,
          rating: 4.8,
          reviewCount: 142,
          availableDays: [2, 4, 6],
          timeSlots: ['8:30 AM', '9:30 AM', '10:30 AM', '1:30 PM'],
        ),
        Doctor(
          id: 'd3',
          name: 'Ramon Bautista',
          title: 'M.D.',
          specialty: 'Internal Medicine',
          about:
              'Dr. Bautista focuses on adults with diabetes, hypertension and '
              'other long-term conditions. He explains lab results and adjusts '
              'maintenance medicines during follow-up visits.',
          imagePath: 'assets/images/doctor_3.png',
          experienceYears: 15,
          patientsServed: 3100,
          rating: 4.7,
          reviewCount: 203,
          availableDays: [1, 2, 4],
          timeSlots: ['9:00 AM', '10:00 AM', '11:00 AM', '3:00 PM'],
        ),
        Doctor(
          id: 'd4',
          name: 'Grace Mendoza',
          title: 'M.D., FPOGS',
          specialty: 'OB-GYN',
          about:
              'Dr. Mendoza handles prenatal check-ups, family planning counseling '
              'and women\'s health concerns. She works with the barangay health '
              'workers on the maternal care program.',
          imagePath: 'assets/images/doctor_4.png',
          experienceYears: 11,
          patientsServed: 1640,
          rating: 4.9,
          reviewCount: 158,
          availableDays: [3, 5, 6],
          timeSlots: ['8:00 AM', '9:00 AM', '1:00 PM', '2:00 PM', '3:00 PM'],
        ),
        Doctor(
          id: 'd5',
          name: 'Paolo Reyes',
          title: 'D.M.D.',
          specialty: 'Dentistry',
          about:
              'Dr. Reyes does dental check-ups, cleaning, simple extractions and '
              'fluoride treatment for children. He also leads the school '
              'tooth-brushing drive every quarter.',
          imagePath: 'assets/images/doctor_5.png',
          experienceYears: 7,
          patientsServed: 1200,
          rating: 4.6,
          reviewCount: 97,
          availableDays: [2, 5],
          timeSlots: ['9:00 AM', '10:00 AM', '11:00 AM', '2:00 PM'],
        ),
        Doctor(
          id: 'd6',
          name: 'Liza Fernandez',
          title: 'M.D., FPDS',
          specialty: 'Dermatology',
          about:
              'Dr. Fernandez treats common skin problems such as rashes, '
              'allergies, acne and fungal infections. She visits the health '
              'center twice a week.',
          imagePath: 'assets/images/doctor_6.png',
          experienceYears: 8,
          patientsServed: 980,
          rating: 4.8,
          reviewCount: 76,
          availableDays: [4, 6],
          timeSlots: ['10:00 AM', '11:00 AM', '1:00 PM', '2:00 PM'],
        ),
      ];

  /// Returns the [n]-th clinic day of [doctor] counted from [from].
  /// Negative [n] counts backwards (for past visits).
  static DateTime _clinicDay(Doctor doctor, DateTime from, int n, String slot) {
    var day = DateTime(from.year, from.month, from.day);
    var found = 0;
    final step = n >= 0 ? 1 : -1;
    while (found < n.abs()) {
      day = day.add(Duration(days: step));
      if (doctor.isAvailableOn(day)) found++;
    }
    return combine(day, slot);
  }

  /// Joins a date with a slot label like "9:30 AM".
  static DateTime combine(DateTime day, String slot) {
    final parts = slot.split(RegExp(r'[: ]'));
    var hour = int.parse(parts[0]);
    final minute = int.parse(parts[1]);
    final isPm = parts[2] == 'PM';
    if (isPm && hour != 12) hour += 12;
    if (!isPm && hour == 12) hour = 0;
    return DateTime(day.year, day.month, day.day, hour, minute);
  }

  /// Sample appointments, built relative to today so "upcoming" items
  /// are always in the future.
  static List<Appointment> appointments(List<Doctor> doctors) {
    final now = DateTime.now();
    Doctor byId(String id) => doctors.firstWhere((d) => d.id == id);

    return [
      Appointment(
        id: 'a1',
        doctor: byId('d1'),
        patientName: 'Juan Dela Cruz',
        patientAge: 34,
        patientGender: 'Male',
        contactNumber: '09171234567',
        reason: 'Follow-up check for high blood pressure',
        dateTime: _clinicDay(byId('d1'), now, 1, '9:00 AM'),
      ),
      Appointment(
        id: 'a2',
        doctor: byId('d2'),
        patientName: 'Mika Dela Cruz',
        patientAge: 4,
        patientGender: 'Female',
        contactNumber: '09171234567',
        reason: 'Scheduled measles and rubella vaccine',
        dateTime: _clinicDay(byId('d2'), now, 1, '9:30 AM'),
      ),
      Appointment(
        id: 'a3',
        doctor: byId('d5'),
        patientName: 'Juan Dela Cruz',
        patientAge: 34,
        patientGender: 'Male',
        contactNumber: '09171234567',
        reason: 'Tooth sensitivity on the lower left side',
        dateTime: _clinicDay(byId('d5'), now, 2, '10:00 AM'),
      ),
      Appointment(
        id: 'a4',
        doctor: byId('d3'),
        patientName: 'Juan Dela Cruz',
        patientAge: 34,
        patientGender: 'Male',
        contactNumber: '09171234567',
        reason: 'Explain results of fasting blood sugar test',
        dateTime: _clinicDay(byId('d3'), now, -2, '10:00 AM'),
        status: AppointmentStatus.completed,
        rating: 5,
        reviewComment: 'Very clear explanation of my lab results. Salamat po!',
      ),
      Appointment(
        id: 'a5',
        doctor: byId('d6'),
        patientName: 'Juan Dela Cruz',
        patientAge: 34,
        patientGender: 'Male',
        contactNumber: '09171234567',
        reason: 'Itchy rash on both arms for one week',
        dateTime: _clinicDay(byId('d6'), now, -1, '11:00 AM'),
        status: AppointmentStatus.completed,
      ),
      Appointment(
        id: 'a6',
        doctor: byId('d4'),
        patientName: 'Maria Dela Cruz',
        patientAge: 31,
        patientGender: 'Female',
        contactNumber: '09181112222',
        reason: 'Family planning counseling',
        dateTime: _clinicDay(byId('d4'), now, -1, '1:00 PM'),
        status: AppointmentStatus.cancelled,
        cancelReason: 'I have a schedule clash',
      ),
    ];
  }

  static List<AppNotification> notifications() {
    final now = DateTime.now();
    return [
      AppNotification(
        id: 'n1',
        title: 'Appointment reminder',
        message: 'You have a check-up with Dr. Villanueva on your next clinic day. '
            'Please arrive 15 minutes early.',
        createdAt: now.subtract(const Duration(minutes: 25)),
        type: NotificationType.reminder,
      ),
      AppNotification(
        id: 'n2',
        title: 'Free immunization day',
        message: 'The health center gives free flu vaccines for seniors this '
            'Saturday, 8 AM to 12 NN.',
        createdAt: now.subtract(const Duration(hours: 5)),
        type: NotificationType.healthTip,
      ),
      AppNotification(
        id: 'n3',
        title: 'Appointment confirmed',
        message: 'Mika\'s vaccine schedule with Dr. Santos is confirmed.',
        createdAt: now.subtract(const Duration(days: 1)),
        type: NotificationType.appointment,
        isRead: true,
      ),
      AppNotification(
        id: 'n4',
        title: 'Health tip: stay hydrated',
        message: 'Drink at least 8 glasses of water a day, especially during '
            'hot weather.',
        createdAt: now.subtract(const Duration(days: 3)),
        type: NotificationType.healthTip,
        isRead: true,
      ),
    ];
  }
}
