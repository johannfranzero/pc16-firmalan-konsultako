import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:konsulta_ko/data/app_repository.dart';
import 'package:konsulta_ko/data/sample_data.dart';
import 'package:konsulta_ko/models/appointment.dart';
import 'package:konsulta_ko/routes/app_routes.dart';
import 'package:konsulta_ko/screens/appointments_screen.dart';
import 'package:konsulta_ko/theme/app_theme.dart';
import 'package:konsulta_ko/widgets/doctor_card.dart';
import 'package:konsulta_ko/widgets/primary_button.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  // Test on a 360 x 780 phone screen.
  setUp(() {
    final view =
        TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
    view.physicalSize = const Size(1080, 2340);
    view.devicePixelRatio = 3;
  });

  testWidgets('Double-tapping a DoctorCard toggles favorite, not open', (
    tester,
  ) async {
    var opened = 0;
    var favorited = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: DoctorCard(
            doctor: SampleData.doctors().first,
            onTap: () => opened++,
            onFavoriteToggle: () => favorited++,
          ),
        ),
      ),
    );

    final card = find.byType(DoctorCard);
    await tester.tap(card);
    await tester.pump(const Duration(milliseconds: 60));
    await tester.tap(card);
    await tester.pumpAndSettle();

    expect(favorited, 1);
    expect(opened, 0);
  });

  testWidgets(
    'Swiping an upcoming appointment asks for a reason, then cancels it',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final repo = AppRepository.instance;
      await repo.load();
      final upcomingBefore = repo
          .appointmentsWithStatus(AppointmentStatus.upcoming)
          .length;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          onGenerateRoute: AppRoutes.onGenerateRoute,
          home: Scaffold(body: AppointmentsScreen(onFindDoctor: ([_]) {})),
        ),
      );

      // Swipe the first card to the left.
      await tester.drag(find.byType(Dismissible).first, const Offset(-500, 0));
      await tester.pumpAndSettle();

      // The Cancel screen opened. Submitting without a reason shows an error.
      expect(find.text('Keep my appointment'), findsOneWidget);
      await tester.tap(find.byType(PrimaryButton));
      await tester.pumpAndSettle();
      expect(find.text('Please choose a reason.'), findsOneWidget);

      // Pick a reason and confirm.
      await tester.tap(find.text('I have a schedule clash'));
      await tester.pumpAndSettle();
      expect(find.text('Please choose a reason.'), findsNothing);
      await tester.tap(find.byType(PrimaryButton));
      await tester.pumpAndSettle();

      // Back on the list: one less upcoming, and an Undo snackbar.
      expect(
        repo.appointmentsWithStatus(AppointmentStatus.upcoming).length,
        upcomingBefore - 1,
      );
      final cancelled = repo.appointmentsWithStatus(
        AppointmentStatus.cancelled,
      );
      expect(
        cancelled.any((a) => a.cancelReason == 'I have a schedule clash'),
        isTrue,
      );
      expect(find.text('Undo'), findsOneWidget);
    },
  );
}
