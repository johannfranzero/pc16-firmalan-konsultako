import 'package:flutter/material.dart';

import 'data/app_repository.dart';
import 'routes/app_routes.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const KonsultaKoApp());
}

class KonsultaKoApp extends StatelessWidget {
  const KonsultaKoApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Rebuilds MaterialApp when the dark mode switch in Settings changes.
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: AppRepository.instance.themeMode,
      builder: (context, themeMode, child) {
        return MaterialApp(
          title: 'KonsultaKo',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: themeMode,
          initialRoute: AppRoutes.splash,
          onGenerateRoute: AppRoutes.onGenerateRoute,
        );
      },
    );
  }
}
