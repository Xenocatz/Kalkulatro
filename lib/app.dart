import 'package:flutter/material.dart';

import 'screens/app_canvas.dart';

class KalkulatroApp extends StatelessWidget {
  const KalkulatroApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kalkulatro',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF57A6E6)),
        scaffoldBackgroundColor: const Color(0xFF1A032A),
        fontFamily: 'Roboto',
      ),
      home: const AppCanvas(),
    );
  }
}
