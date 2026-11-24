import 'package:flutter/foundation.dart';

// Session-only demo data. Never treat these values as medical measurements.
final ValueNotifier<Set<int>> completedExerciseIds = ValueNotifier<Set<int>>(<int>{});
final ValueNotifier<List<DemoAppointment>> demoAppointments = ValueNotifier<List<DemoAppointment>>(<DemoAppointment>[]);

class DemoAppointment {
  const DemoAppointment({required this.dateTime, required this.mode});
  final DateTime dateTime;
  final String mode;
}
