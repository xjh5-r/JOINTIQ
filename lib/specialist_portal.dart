import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'rehab_store.dart';
import 'rehab_theme.dart';
import 'specialist_care_editor.dart';
import 'nexora_messages_page.dart';
import 'nexora_patients_page.dart';
import 'nexora_assessment_page.dart';
import 'nexora_exercise_library.dart';
import 'nexora_reports_page.dart';
import 'nexora_sessions_page.dart';

class SpecialistPortal extends StatelessWidget {
  const SpecialistPortal({super.key});
  @override Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('NEXORA | بوابة الأخصائي'), actions: [IconButton(tooltip: 'تسجيل خروج', onPressed: () => FirebaseAuth.instance.signOut(), icon: const Icon(Icons.logout))]),
    body: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 900), child: ListView(padding: const EdgeInsets.all(18), children: [
    StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
  stream: FirebaseFirestore.instance
      .collection('users')
      .doc(FirebaseAuth.instance.currentUser!.uid)
      .snapshots(),
  builder: (context, snapshot) {
    final data = snapshot.data?.data();
    final name = data?['displayName'] as String? ?? 'الأخصائي';
    final specialty = data?['specialty'] as String? ?? 'غير محدد';

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF157E91),
            Color(0xFF20475B),
          ],
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'مرحباً بك، $name',
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            'التخصص: $specialty',
            style: const TextStyle(
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  },
),
      const SizedBox(height: 16),
      const DemoNote(message: 'صفحات التقارير المتقدمة أدناه توضيحية. هذه اللوحة فقط تعرض البيانات المسجّلة فعلياً والمصرح بها للأخصائي.'),
      const SizedBox(height: 18),
      const Text('PT Dashboard | خدمات الأخصائي', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800)),
      const SizedBox(height: 10),
      LayoutBuilder(builder: (context, c) => Wrap(spacing: 9, runSpacing: 9, children: [
        _PortalLink(Icons.people_outline, 'Patients | المرضى', const NexoraPatientsPage(), c.maxWidth),
        _PortalLink(Icons.monitor_heart_outlined, 'Assessment | تقييم ROM', NexoraPatientPicker(title: 'Assessment | اختيار المريض', pageFor: (id,name) => NexoraAssessmentPage(patientId:id, patientName:name)), c.maxWidth),
        _PortalLink(Icons.edit_note, 'Treatment Plans | الخطط', NexoraPatientPicker(title: 'Treatment Plans | اختيار المريض', pageFor: (id,name) => SpecialistCareEditor(patientId:id, patientName:name)), c.maxWidth),
        _PortalLink(Icons.video_library_outlined, 'Exercise Library | التمارين', const NexoraExerciseLibraryPage(), c.maxWidth),
        _PortalLink(Icons.settings_remote_outlined, 'Device Control | الجبيرة', NexoraPatientPicker(title: 'Device Control | إعدادات الخطة', pageFor: (id,name) => SpecialistCareEditor(patientId:id, patientName:name)), c.maxWidth),
        _PortalLink(Icons.bar_chart, 'Progress Reports | التقارير', NexoraPatientPicker(title: 'Progress Reports | اختيار المريض', pageFor: (id,name) => NexoraReportsPage(patientId:id, patientName:name)), c.maxWidth),
        _PortalLink(Icons.event_available_outlined, 'Sessions | الجلسات', const NexoraSpecialistSessionsPage(), c.maxWidth),
        _PortalLink(Icons.chat_bubble_outline, 'Messages | الرسائل', NexoraPatientPicker(title: 'Messages | اختيار المريض', pageFor: (id,name) => NexoraMessagesPage(patientId:id, title:'رسائل $name')), c.maxWidth),
      ])),
      const SizedBox(height: 24),
      const Text('المواعيد الواردة', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800)),
      const SizedBox(height: 12),
      StreamBuilder<QuerySnapshot<Map<String,dynamic>>>(stream: RehabStore.specialistAppointments(), builder: (context, snapshot) {
        if(snapshot.hasError) return const RehabCard(child: Text('تعذر قراءة المواعيد. راجعي قواعد Firestore.'));
        if(!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final docs=snapshot.data!.docs.toList()..sort((a,b) => (b.data()['startsAt'] as Timestamp).compareTo(a.data()['startsAt'] as Timestamp));
        if(docs.isEmpty) return const RehabCard(child: Text('لا توجد طلبات مواعيد بعد.'));
        return Column(children: [for(final doc in docs) Padding(padding: const EdgeInsets.only(bottom: 10), child: RehabCard(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text('معرّف المريض: ${doc.data()['patientId']}', style: const TextStyle(fontSize: 12, color: Colors.black54)),
          const SizedBox(height: 8),
          Text('${doc.data()['kind']} • ${_displayDate(doc.data()['startsAt'] as Timestamp, context)}', style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text('الحالة: ${_status(doc.data()['status'] as String?)}'),
          if(doc.data()['status'] == 'requested') Wrap(spacing: 8, children: [
            FilledButton(onPressed: () => _appointmentDialog(context, doc.id), child: const Text('قبول وتحديد رابط الجلسة')),
            OutlinedButton(onPressed: () async {try {await RehabStore.respondToAppointment(doc.id, 'declined');} catch (_) {if(context.mounted) _message(context,'تعذر تحديث الموعد');}}, child: const Text('رفض')),
          ]),
          if(doc.data()['status']=='approved') Text('رابط الجلسة: ${(doc.data()['meetingUrl'] as String? ?? '').isEmpty ? 'غير مضاف' : doc.data()['meetingUrl']}', style: const TextStyle(fontSize: 12)),
        ])))]);
      }),
      const SizedBox(height: 24),
      const Text('مرضاي', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800)),
      const SizedBox(height: 12),
      StreamBuilder<QuerySnapshot<Map<String,dynamic>>>(stream: RehabStore.assignedPatients(), builder: (context, snapshot) {
        if(snapshot.hasError) return const RehabCard(child: Text('تعذر عرض المرضى. تحققي من قواعد الوصول.'));
        if(!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        if(snapshot.data!.docs.isEmpty) return const RehabCard(child: Text('لم يتم تعيين مرضى لهذا الحساب بعد.'));
        return Column(children: [for(final doc in snapshot.data!.docs) Padding(padding: const EdgeInsets.only(bottom: 10), child: RehabCard(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        ListTile(leading: const CircleAvatar(child: Icon(Icons.person_outline)), title: Text('${doc.data()['displayName'] ?? 'مريض'}'), subtitle: const Text('السجل والخطة والمتابعة'), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => PatientProgressPage(patientId: doc.id, name: '${doc.data()['displayName'] ?? 'مريض'}')))),
        Wrap(spacing: 8, runSpacing: 4, children: [
          OutlinedButton.icon(icon: const Icon(Icons.edit_note), label: const Text('تعديل خطة التأهيل'), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SpecialistCareEditor(patientId: doc.id, patientName: '${doc.data()['displayName'] ?? 'مريض'}')))),
          OutlinedButton.icon(icon: const Icon(Icons.chat_bubble_outline), label: const Text('مراسلة المريض'), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => NexoraMessagesPage(patientId: doc.id, title: 'التواصل مع المريض')))),
        ]),
      ])))]);
      }),
    ]))),
  );
}
class _PortalLink extends StatelessWidget {
  const _PortalLink(this.icon, this.label, this.page, this.maxWidth);
  final IconData icon;
  final String label;
  final Widget page;
  final double maxWidth;
  @override Widget build(BuildContext context) => SizedBox(
    width: maxWidth >= 650 ? (maxWidth - 18) / 3 : (maxWidth >= 420 ? (maxWidth - 9)/2 : maxWidth),
    child: OutlinedButton.icon(
      icon: Icon(icon, size: 19),
      label: Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12)),
      onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => page)),
      style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 18)),
    ),
  );
}

class PatientProgressPage extends StatelessWidget {
  const PatientProgressPage({super.key, required this.patientId, required this.name});
  final String patientId, name;
  @override Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: Text('تقدم $name')), body: StreamBuilder<QuerySnapshot<Map<String,dynamic>>>(
    stream: RehabStore.db.collection('users').doc(patientId).collection('days').orderBy(FieldPath.documentId, descending: true).limit(30).snapshots(),
    builder: (context,snapshot) {
      if(snapshot.hasError) return const Center(child: Text('تعذر قراءة سجل التمارين.'));
      if(!snapshot.hasData) return const Center(child: CircularProgressIndicator());
      final days=snapshot.data!.docs;
      return Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 700), child: ListView(padding: const EdgeInsets.all(18), children: [
        const DemoNote(message: 'المؤشر مبني على تسجيل المريض للتمارين، وليس على قياسات الحساسات أو التحقق السريري.'),
        const SizedBox(height: 16),
        if(days.isEmpty) const RehabCard(child: Text('لا يوجد سجل تمارين بعد.')),
        for(final day in days) Padding(padding: const EdgeInsets.only(bottom: 10), child: RehabCard(child: ListTile(leading: const Icon(Icons.insights, color: RehabTheme.teal), title: Text('التاريخ: ${day.id}'), subtitle: Text('الإنجاز المسجّل: ${((day.data()['completed'] as List<dynamic>?) ?? []).length} من 3'), trailing: const Icon(Icons.check_circle_outline))))
      ])));
    },
  ));
}
Future<void> _appointmentDialog(BuildContext context, String id) async {
  final controller=TextEditingController();
  final result=await showDialog<String>(context:context,builder:(dialogContext)=>AlertDialog(
    title:const Text('تأكيد الجلسة'),
    content:Column(mainAxisSize:MainAxisSize.min,children:[const Text('أضيفي رابط اجتماع آمن يبدأ بـ https:// أو اتركيه فارغاً للمتابعة دون رابط.'), const SizedBox(height:12),TextField(controller:controller,decoration:const InputDecoration(labelText:'رابط الجلسة (اختياري)'))]),
    actions:[TextButton(onPressed:()=>Navigator.pop(dialogContext),child:const Text('إلغاء')),FilledButton(onPressed:()=>Navigator.pop(dialogContext,controller.text.trim()),child:const Text('تأكيد'))],
  ));
  controller.dispose();
  if(result == null || !context.mounted) return;
  if(result.isNotEmpty && !(Uri.tryParse(result)?.hasScheme == true && Uri.tryParse(result)?.scheme == 'https' && Uri.tryParse(result)?.host.isNotEmpty == true)) { _message(context,'رابط الجلسة يجب أن يبدأ بـ https://'); return; }
  try {await RehabStore.respondToAppointment(id, 'approved', meetingUrl: result); if(context.mounted) _message(context,'تم تأكيد الموعد');}
  catch (_) {if(context.mounted) _message(context,'تعذر تحديث الموعد');}
}
void _message(BuildContext context,String message)=>ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text(message)));
String _status(String? value) => switch(value){'requested'=>'بانتظار الموافقة','approved'=>'مؤكد','declined'=>'مرفوض',_=>'غير معروف'};
String _displayDate(Timestamp t, BuildContext context){final d=t.toDate(); return '${d.day}/${d.month}/${d.year} • ${TimeOfDay.fromDateTime(d).format(context)}';}
