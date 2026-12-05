// Copyright (c) 2026 Antonio Leonardo Pérez Pereira (DARKATOV) — ATO LABS.
// Todos los derechos reservados.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'screens/home_screen.dart';
import 'services/alarm_service.dart';
import 'services/weather_service.dart';
import 'state/appearance_controller.dart';
import 'state/music_controller.dart';
import 'state/pomodoro_controller.dart';
import 'state/tasks_controller.dart';
import 'state/weather_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => PomodoroController(prefs)),
        ChangeNotifierProvider(create: (_) => TasksController(prefs)),
        ChangeNotifierProvider(create: (_) => MusicController(prefs)),
        ChangeNotifierProvider(create: (_) => AppearanceController()),
        ChangeNotifierProvider(
          create: (_) => WeatherController(WeatherService())..init(),
        ),
        Provider(create: (_) => AlarmService(), dispose: (_, a) => a.dispose()),
      ],
      child: const LofiPomodoroApp(),
    ),
  );
}

class LofiPomodoroApp extends StatelessWidget {
  const LofiPomodoroApp({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFFE85448),
      brightness: Brightness.dark,
      surface: const Color(0xFF1A1426),
    );
    return MaterialApp(
      title: 'Lofi Pomodoro',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: scheme,
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFF120E1C),
        cardTheme: CardThemeData(
          color: const Color(0xFF1E1730),
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        ),
      ),
      home: const HomeScreen(),
    );
  }
}
