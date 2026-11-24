import 'package:flutter/material.dart';
import 'specialist_pages.dart';

// Run this standalone preview with:
// flutter run -d chrome -t lib/specialist_preview.dart
void main() => runApp(const SpecialistPreviewApp());

class SpecialistPreviewApp extends StatelessWidget {
  const SpecialistPreviewApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Smart Rehab - Specialist Preview',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2478B8)), useMaterial3: true),
    home: const SpecialistDashboardPage(),
  );
}
