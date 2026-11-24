import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Access is enforced by firestore.rules, not by UI labels.
class RehabStore {
  static final db = FirebaseFirestore.instance;
  static String get uid => FirebaseAuth.instance.currentUser!.uid;
  static String dayKey([DateTime? day]) {
    final d = day ?? DateTime.now();
    return '${d.year}${d.month.toString().padLeft(2, '0')}${d.day.toString().padLeft(2, '0')}';
  }
  static DocumentReference<Map<String, dynamic>> get today => db.collection('users').doc(uid).collection('days').doc(dayKey());
  static Stream<DocumentSnapshot<Map<String, dynamic>>> todayStream() => today.snapshots();
  static Future<void> toggleExercise(int id, bool completed) async {
    await db.runTransaction((tx) async {
      final ref = today;
      final snapshot = await tx.get(ref);
      final old = List<int>.from((snapshot.data()?['completed'] as List<dynamic>? ?? []).whereType<num>().map((v) => v.toInt()));
      if (completed && !old.contains(id)) old.add(id);
      if (!completed) old.remove(id);
      tx.set(ref, {'completed': old, 'updatedAt': FieldValue.serverTimestamp()}, SetOptions(merge: true));
    });
  }
  static Stream<QuerySnapshot<Map<String, dynamic>>> patientAppointments() => db.collection('appointments').where('patientId', isEqualTo: uid).snapshots();
  static Stream<QuerySnapshot<Map<String, dynamic>>> specialistAppointments() => db.collection('appointments').where('specialistId', isEqualTo: uid).snapshots();
  static Future<void> requestAppointment({required String specialistId, required DateTime at, required String kind}) async {
    await db.collection('appointments').add({
      'patientId': uid, 'specialistId': specialistId,
      'startsAt': Timestamp.fromDate(at), 'kind': kind,
      'status': 'requested', 'meetingUrl': '',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
  static Future<void> respondToAppointment(String id, String status, {String meetingUrl = ''}) async {
    await db.collection('appointments').doc(id).update({'status': status, 'meetingUrl': meetingUrl});
  }
  static Stream<QuerySnapshot<Map<String, dynamic>>> assignedPatients() => db.collection('users').where('role', isEqualTo: 'patient').where('assignedSpecialistId', isEqualTo: uid).snapshots();
}
