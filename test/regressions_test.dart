// Tests for two bugs found during the final code review, so they stay fixed.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:konsulta_ko/data/app_repository.dart';
import 'package:konsulta_ko/data/sample_data.dart';
import 'package:konsulta_ko/models/appointment.dart';
import 'package:konsulta_ko/routes/app_routes.dart';
import 'package:konsulta_ko/screens/book_appointment_screen.dart';
import 'package:konsulta_ko/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  // Bug 1: rescheduling a visit whose date already passed broke the date
  // picker ("initialDate must be on or after firstDate").
  testWidgets('Rescheduling a past visit opens the date picker', (
    tester,
  ) async {
    final doctor = SampleData.doctors().first; // clinic Mon, Wed, Fri
    var past = DateTime.now().subtract(const Duration(days: 7));
    while (!doctor.isAvailableOn(past)) {
      past = past.subtract(const Duration(days: 1));
    }
    final visit = Appointment(
      id: 'old',
      doctor: doctor,
      patientName: 'Juan Dela Cruz',
      patientAge: 34,
      patientGender: 'Male',
      contactNumber: '09171234567',
      reason: 'Follow-up check',
      dateTime: DateTime(past.year, past.month, past.day, 9),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: BookAppointmentScreen(
          args: BookAppointmentArgs(doctor: doctor, existing: visit),
        ),
      ),
    );
    await tester.tap(find.byIcon(Icons.calendar_month_rounded).first);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(DatePickerDialog), findsOneWidget);
  });

  // Bug 2: tapping Undo after leaving the screen threw "setState() called
  // after dispose()" and did not bring the item back.
  testWidgets('Undo still works after leaving Notifications', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final repo = AppRepository.instance;
    await repo.load();
    final before = repo.notifications.length;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        onGenerateRoute: AppRoutes.onGenerateRoute,
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () =>
                    Navigator.pushNamed(context, AppRoutes.notifications),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    // Swipe a notification away, then leave while the snackbar is showing.
    await tester.drag(find.byType(Dismissible).first, const Offset(-500, 0));
    await tester.pumpAndSettle();
    expect(repo.notifications.length, before - 1);
    Navigator.of(tester.element(find.byType(Dismissible).first)).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(repo.notifications.length, before);
  });
}
