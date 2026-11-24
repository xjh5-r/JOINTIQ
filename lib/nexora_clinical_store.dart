import 'package:cloud_firestore/cloud_firestore.dart';
import 'rehab_store.dart';

/// Data is intentionally scoped to the signed-in user and their assigned clinician.
/// Every write is also checked by firestore.rules.
class NexoraClinicalStore {
  static FirebaseFirestore get db => RehabStore.db;
  static String get uid => RehabStore.uid;

  static Stream<QuerySnapshot<Map<String, dynamic>>> linkRequests() =>
      db.collection('pairRequests').where('specialistId', isEqualTo: uid).snapshots();

  static Future<void> requestSpecialist(String specialistId) =>
      db.collection('pairRequests').doc(uid).set({
        'patientId': uid,
        'specialistId': specialistId.trim(),
        'createdAt': FieldValue.serverTimestamp(),
      });

  static Future<void> acceptPatient(String patientId) async {
    await db.collection('users').doc(patientId).update({
      'assignedSpecialistId': uid,
    });
    // A stale request is harmless; the patient is now assigned by the server rules.
    await db.collection('pairRequests').doc(patientId).delete();
  }

  static Stream<DocumentSnapshot<Map<String, dynamic>>> clinicalProfile(String patientId) =>
      db.collection('users').doc(patientId).collection('clinical').doc('profile').snapshots();

  static Future<void> saveClinicalProfile(String patientId, {
    required String diagnosis,
    required String joint,
    required String notes,
  }) => db.collection('users').doc(patientId).collection('clinical').doc('profile').set({
        'diagnosis': diagnosis.trim(),
        'joint': joint,
        'notes': notes.trim(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

  static Stream<QuerySnapshot<Map<String, dynamic>>> assessments(String patientId) =>
      db.collection('users').doc(patientId).collection('assessments')
          .orderBy('recordedAt', descending: true).limit(60).snapshots();

  static Future<void> addAssessment(String patientId, {
    required String joint,
    required double flexion,
    required double extension,
    required String notes,
  }) => db.collection('users').doc(patientId).collection('assessments').add({
        'joint': joint,
        'flexion': flexion,
        'extension': extension,
        'notes': notes.trim(),
        'recordedAt': FieldValue.serverTimestamp(),
      });

  static Stream<QuerySnapshot<Map<String, dynamic>>> exerciseLibrary() =>
      db.collection('users').doc(uid).collection('exerciseLibrary').snapshots();

  static Future<void> addExercise({
    required String title,
    required String joint,
    required String instructions,
    required String videoUrl,
  }) => db.collection('users').doc(uid).collection('exerciseLibrary').add({
        'title': title.trim(),
        'joint': joint,
        'instructions': instructions.trim(),
        'videoUrl': videoUrl.trim(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

  static Future<void> deleteExercise(String id) =>
      db.collection('users').doc(uid).collection('exerciseLibrary').doc(id).delete();

  static Future<void> completeSession(String appointmentId) =>
      db.collection('appointments').doc(appointmentId).update({'status': 'completed'});
}
