import 'package:flutter/material.dart';
import 'package:id8devhub/feature/visits/presentation/pages/todays_visit.dart';

void main() {
  runApp(const FieldVisitsApp());
}

class FieldVisitsApp extends StatelessWidget {
  const FieldVisitsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Field Visits',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2563EB)),
        useMaterial3: true,
      ),
      home: const TodayVisitsScreen(),
    );
  }
}
