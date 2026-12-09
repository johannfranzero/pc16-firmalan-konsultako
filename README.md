# KonsultaKo

KonsultaKo helps barangay residents book and track check-ups with their health center doctors.

**Developer:** Empeño, AJ; Firmalan, Johann Franz F.; Musñgi, Trishia; Perante, Queen Czyrille; Sagad, Jose Romeo; Suay, Joseph, 3.6 BSIT<br>
**Course:** PC16 Mobile Development with Lab, Milestone 3

## Target User and Problem

KonsultaKo is for adult residents (about 18 to 60 years old) of a barangay served by a barangay health center, who book visits for themselves and for family members such as young children and elderly parents. Today they have to go to the health center in person to find out which doctor is in, and then line up early to get a slot. KonsultaKo shows each doctor's clinic days and time slots and lets residents book, reschedule, cancel and review their visits on their phone, even without an internet connection.

## Features

### Must-have
- [x] Search, filter by specialty and sort the health center's doctors
- [x] Doctor details with clinic days, time slots and a Book Appointment button
- [x] Book, reschedule and cancel appointments through a validated form
- [x] Upcoming / Completed / Cancelled tabs with swipe to cancel and long-press options
- [x] Favorite doctors, in-app notifications and an editable profile
- [x] Light and dark theme; bookings, favorites, profile and settings saved on the phone

### Nice-to-have
- [x] Star-rating reviews of completed visits
- [x] Onboarding pages and sort options for the doctor list
- [x] Simulated log in and sign up with a demo account

## Screenshots

| Splash | Onboarding | Log In |
|------|--------|----------|
| ![Splash](screenshots/splash.png) | ![Onboarding](screenshots/onboarding.png) | ![Log In](screenshots/login.png) |

| Sign Up | Home | Doctors |
|------|--------|----------|
| ![Sign Up](screenshots/sign_up.png) | ![Home](screenshots/home.png) | ![Doctors](screenshots/doctors.png) |

| Doctor Details | Book Appointment | Appointments |
|------|--------|----------|
| ![Doctor Details](screenshots/doctor_details.png) | ![Book Appointment](screenshots/book_appointment.png) | ![Appointments](screenshots/appointments.png) |

| Cancel Appointment | Review | Favorites |
|------|--------|----------|
| ![Cancel Appointment](screenshots/cancel_appointment.png) | ![Review](screenshots/review.png) | ![Favorites](screenshots/favorites.png) |

| Notifications | Profile | Edit Profile |
|------|--------|----------|
| ![Notifications](screenshots/notifications.png) | ![Profile](screenshots/profile.png) | ![Edit Profile](screenshots/edit_profile.png) |

| Settings | Home (dark mode) | |
|------|--------|----------|
| ![Settings](screenshots/settings.png) | ![Home dark mode](screenshots/home_dark.png) | |

## How to Run

**Flutter version:** Flutter 3.38.4 • channel stable (Dart 3.10.3)

1. Clone the repo: `git clone https://github.com/johannfranzero/pc16-firmalan-konsultako.git`
2. Open the folder in VS Code or Android Studio
3. Run `flutter pub get`
4. Start an emulator or connect an Android phone
5. Run `flutter run`

Or install the APK from the [v1.0 Release](https://github.com/johannfranzero/pc16-firmalan-konsultako/releases/tag/v1.0) on an Android 7.0 or newer phone.

**Demo account:** `juan@konsultako.ph` / `Konsulta123` (the Log In screen also has a **Use** button that fills these in).

**Demo video:** [pc16-firmalan-konsultako-demo.mp4 on Google Drive](https://drive.google.com/file/d/1RVdwDmSI2JKszVEqvZF4fy3a_KwHn3Lu/view?usp=sharing)

## Folder Structure

- `lib/models/` - the Doctor, Appointment, UserProfile and AppNotification classes
- `lib/data/` - the sample data and the repository that keeps the lists and saves them to the phone
- `lib/screens/` - one file per screen (17 files, including the splash screen and the bottom-navigation shell)
- `lib/widgets/` - 15 reusable widgets such as DoctorCard, AppointmentCard and LabeledTextField
- `lib/theme/` - the light and dark ThemeData and the spacing values
- `lib/routes/` - the named routes and the custom page transition
- `lib/utils/` - form validators and date formatters
- `assets/` - the League Spartan font files and the app's images
- `test/` - unit and widget tests (`flutter test`)
- `screenshots/` - the screenshots used in this README

## Known Issues and Limitations

- Data is stored only on the phone (shared_preferences). It is lost if the app is uninstalled or its data is cleared, and the health center does not receive the bookings.
- The log in is simulated with one local account. The sign-up password is stored on the phone in plain text, for demonstration only.
- Reminders appear only inside the app's Notifications screen; no push notification or SMS is sent.
- Because a doctor card also reacts to a double-tap (to add a favorite), a single tap opens the doctor's details after a short delay of about 0.3 seconds.
- The release APK is signed with a development key, so a newer build from another computer must be installed after uninstalling the old one.
- Doctor information is fictional sample data. Chat, payment and map features were left out because they need live servers.
- The app has not been tested with the TalkBack screen reader.

## Credits

- Images: the logo, doctor portraits and other pictures in `assets/images/` are original illustrations made for this project
- Font: League Spartan from [Google Fonts](https://fonts.google.com/specimen/League+Spartan) (SIL Open Font License 1.1)
- Icons: Material Icons, included with the Flutter SDK
- Packages: [shared_preferences](https://pub.dev/packages/shared_preferences) - saves bookings, favorites and settings on the phone; [intl](https://pub.dev/packages/intl) - formats dates and times; [flutter_lints](https://pub.dev/packages/flutter_lints) - code style checks
- AI tools used: Claude (Anthropic), through Claude Code - used to write and test the Flutter code, draw the app's illustrations, and draft the documentation, proposal and this README
