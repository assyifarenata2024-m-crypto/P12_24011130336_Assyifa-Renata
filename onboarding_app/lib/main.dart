import 'package:flutter/material.dart';
import 'router.dart';
import 'services/prefs_service.dart';

late final ValueNotifier<ThemeMode> themeNotifier;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized(); // wajib sebelum await
  await PrefsService.init();
  themeNotifier = ValueNotifier<ThemeMode>(
    PrefsService.isDarkMode() ? ThemeMode.dark : ThemeMode.light,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (context, mode, _) {
        return MaterialApp.router(
          title: 'Onboarding App',
          debugShowCheckedModeBanner: false,
          themeMode: mode,
          theme: ThemeData(
            colorSchemeSeed: Colors.teal,
            brightness: Brightness.light,
          ),
          darkTheme: ThemeData(
            colorSchemeSeed: Colors.teal,
            brightness: Brightness.dark,
          ),
          routerConfig: router,
        );
      },
    );
  }
}