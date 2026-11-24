import 'package:cloud_firestore/cloud_firestore.dart';
import 'rehab_store.dart';

/// Digital clinician-authored plan. It cannot actuate or mechanically limit a splint.
class NexoraPlan {
  NexoraPlan({
    required this.joint,
    required this.mode,
    required this.romMin,
    required this.romMax,
    required this.instructions,
    required this.exercises,
    required this.repetitions,
    List<String>? videoUrls,
    List<String>? weekDays,
    this.sessionsTarget = 0,
  })  : videoUrls = videoUrls ?? ['', '', ''],
        weekDays = weekDays ?? ['sat', 'sun', 'mon', 'tue', 'wed', 'thu', 'fri'];

  final String joint, mode, instructions;
  final double romMin, romMax;
  final List<String> exercises;
  final List<int> repetitions;
  final List<String> videoUrls;
  final List<String> weekDays;
  final int sessionsTarget;

  static const joints = <String, String>{
    'knee': 'الركبة', 'ankle': 'الكاحل', 'elbow': 'الكوع',
    'wrist': 'الرسغ', 'shoulder': 'الكتف',
  };
  static const modes = <String, String>{
    'splint': 'التثبيت · Splint',
    'support': 'الدعم · Support',
    'rehab': 'التأهيل · Rehabilitation',
  };
  static const days = <String, String>{
    'sat': 'السبت', 'sun': 'الأحد', 'mon': 'الإثنين',
    'tue': 'الثلاثاء', 'wed': 'الأربعاء', 'thu': 'الخميس', 'fri': 'الجمعة',
  };
  static const exampleExercises = <String>['تمرين موصوف 1', 'تمرين موصوف 2', 'تمرين موصوف 3'];

  factory NexoraPlan.fromMap(Map<String, dynamic> map) {
    final titles = (map['exercises'] as List<dynamic>? ?? []).whereType<String>().toList();
    final reps = (map['repetitions'] as List<dynamic>? ?? [])
        .whereType<num>().map((n) => n.toInt()).toList();
    final videos = (map['videoUrls'] as List<dynamic>? ?? []).whereType<String>().toList();
    final schedule = (map['weekDays'] as List<dynamic>? ?? []).whereType<String>()
        .where((d) => days.containsKey(d)).toList();
    return NexoraPlan(
      joint: map['joint'] as String? ?? 'knee',
      mode: map['mode'] as String? ?? 'splint',
      romMin: (map['romMin'] as num? ?? 0).toDouble(),
      romMax: (map['romMax'] as num? ?? 0).toDouble(),
      instructions: map['instructions'] as String? ?? '',
      exercises: titles.length == 3 ? titles : exampleExercises,
      repetitions: reps.length == 3 ? reps : [0, 0, 0],
      videoUrls: videos.length == 3 ? videos : ['', '', ''],
      weekDays: schedule.isEmpty ? days.keys.toList() : schedule,
      sessionsTarget: (map['sessionsTarget'] as num? ?? 0).toInt(),
    );
  }

  static DocumentReference<Map<String, dynamic>> reference(String patientId) =>
      RehabStore.db.collection('users').doc(patientId).collection('care').doc('active');

  static Stream<DocumentSnapshot<Map<String, dynamic>>> watch(String patientId) =>
      reference(patientId).snapshots();

  static Future<void> save(String patientId, NexoraPlan plan) => reference(patientId).set({
        'joint': plan.joint,
        'mode': plan.mode,
        'romMin': plan.romMin,
        'romMax': plan.romMax,
        'instructions': plan.instructions,
        'exercises': plan.exercises,
        'repetitions': plan.repetitions,
        'videoUrls': plan.videoUrls,
        'weekDays': plan.weekDays,
        'sessionsTarget': plan.sessionsTarget,
        'updatedAt': FieldValue.serverTimestamp(),
      });
}
