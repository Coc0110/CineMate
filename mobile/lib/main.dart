import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';

void main() {
  runApp(const CineMateApp());
}

class CineMateApp extends StatelessWidget {
  const CineMateApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CineMate',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkCinemaTheme,
      home: const Scaffold(
        body: Center(
          child: Text('CineMate Mobile App - Ready for Sprint 1'),
        ),
      ),
    );
  }
}
