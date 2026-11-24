import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'nexora_clinical_store.dart';
import 'nexora_plan.dart';
import 'rehab_store.dart';
import 'rehab_theme.dart';
import 'specialist_care_editor.dart';
import 'nexora_assessment_page.dart';
import 'nexora_reports_page.dart';
import 'nexora_messages_page.dart';

class NexoraPatientLinkPage extends StatefulWidget {
  const NexoraPatientLinkPage({super.key});
  @override State<NexoraPatientLinkPage> createState() => _NexoraPatientLinkPageState();
}
class _NexoraPatientLinkPageState extends State<NexoraPatientLinkPage> {
  final clinicianId = TextEditingController();
  bool busy = false;
  @override void dispose() { clinicianId.dispose(); super.dispose(); }
  Future<void> send() async {
    final id = clinicianId.text.trim();
    if (id.length < 10 || id == RehabStore.uid || id.contains('/')) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('أدخلي معرّف UID الصحيح للأخصائي'))); return;
    }
    setState(() => busy = true);
    try {
      await NexoraClinicalStore.requestSpecialist(id);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم إرسال الطلب. يحتاج الأخصائي الموافقة من صفحة Patients.')));
    } catch (e) {
  debugPrint('PAIR REQUEST ERROR: $e');
  if (mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('خطأ الربط: $e')),
    );
  }
    } finally { if (mounted) setState(() => busy = false); }
  }
  @override Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('ربط حسابي بالأخصائي')), body: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 620), child: ListView(padding: const EdgeInsets.all(18), children: [
    const DemoNote(message: 'استخدمي حسابات تجريبية فقط. لا يستطيع أي أخصائي الاطلاع على بياناتك إلا بعد إرسال الطلب وموافقته.'),
    const SizedBox(height: 14),
    StreamBuilder<DocumentSnapshot<Map<String,dynamic>>>(stream: RehabStore.db.collection('users').doc(RehabStore.uid).snapshots(), builder: (context, snap) {
      final assigned = snap.data?.data()?['assignedSpecialistId'] as String? ?? '';
      return RehabCard(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(assigned.isEmpty ? 'ليس لديك أخصائي معيّن بعد' : 'تم ربطك بالأخصائي بنجاح', style: const TextStyle(fontWeight: FontWeight.bold)),
        if (assigned.isNotEmpty) SelectableText('UID الأخصائي: $assigned'),
      ]));
    }),
    const SizedBox(height: 15),
    StreamBuilder<DocumentSnapshot<Map<String,dynamic>>>(stream: RehabStore.db.collection('pairRequests').doc(RehabStore.uid).snapshots(), builder:(context,snap) {
      if (!snap.hasData || !snap.data!.exists) return const SizedBox.shrink();
      return RehabCard(child: Text('يوجد طلب ربط مُرسل إلى: ${snap.data!.data()?['specialistId'] ?? ''}'));
    }),
    const SizedBox(height: 15),
    RehabCard(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const Text('أدخلي معرّف الأخصائي (UID)', style: TextStyle(fontWeight: FontWeight.bold)),
      const SizedBox(height: 10),
      TextField(controller: clinicianId, decoration: const InputDecoration(labelText: 'UID من حساب الأخصائي في Nexora')),
      const SizedBox(height: 12),
      FilledButton.icon(onPressed: busy ? null : send, icon: const Icon(Icons.person_add_alt_1), label: Text(busy ? 'جارٍ الإرسال...' : 'إرسال طلب الربط')),
    ])),
  ]))));
}

/// Reusable clinician-only list picker for the assessment, plans and reports modules.
class NexoraPatientPicker extends StatelessWidget {
  const NexoraPatientPicker({super.key, required this.title, required this.pageFor});
  final String title;
  final Widget Function(String patientId, String patientName) pageFor;
  @override Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: Text(title)), body: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 800), child: StreamBuilder<QuerySnapshot<Map<String,dynamic>>>(
    stream: RehabStore.assignedPatients(), builder: (context, snap) {
      if (snap.hasError) return const Center(child: Text('تعذر تحميل قائمة المرضى'));
      if (!snap.hasData) return const Center(child: CircularProgressIndicator());
      if (snap.data!.docs.isEmpty) return const Center(child: Text('ما عندك مرضى مرتبطون بعد. افتحي صفحة Patients لاستقبال طلب الربط.'));
      return ListView(padding: const EdgeInsets.all(18), children: [
        for (final d in snap.data!.docs) Padding(padding: const EdgeInsets.only(bottom: 10), child: RehabCard(child: ListTile(
          leading: const CircleAvatar(child: Icon(Icons.person_outline)),
          title: Text('${d.data()['displayName'] ?? 'مريض'}'),
          subtitle: const Text('اختاري لعرض التفاصيل'),
          trailing: const Icon(Icons.chevron_left),
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => pageFor(d.id, '${d.data()['displayName'] ?? 'مريض'}'))),
        ))),
      ]);
    },
  ))));
}

class NexoraPatientsPage extends StatelessWidget {
  const NexoraPatientsPage({super.key});
  @override Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('Patients | المرضى')), body: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 850), child: ListView(padding: const EdgeInsets.all(18), children: [
    const Text('ملفات المرضى والطلبات', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
    const SizedBox(height: 10),
    const DemoNote(message: 'إضافة المريض بأمان: ينشئ المريض حسابه، ويرسل UID الأخصائي من التطبيق. ثم توافقين على الطلب من هنا؛ لا يمكن إنشاء حساب آخر بكلمة مروره من لوحة الطبيب.'),
    const SizedBox(height: 10),
    RehabCard(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const Text('معرّف حسابك للأعضاء الجدد', style: TextStyle(fontWeight: FontWeight.bold)),
      const SizedBox(height: 6),
      SelectableText(RehabStore.uid),
      const SizedBox(height: 8),
      OutlinedButton.icon(onPressed: () async { await Clipboard.setData(ClipboardData(text: RehabStore.uid)); if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم نسخ UID'))); }, icon: const Icon(Icons.copy), label: const Text('نسخ UID وإرساله للمريض')),
    ])),
    const SizedBox(height: 24),
    const Text('طلبات الانضمام', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
    const SizedBox(height: 10),
    StreamBuilder<QuerySnapshot<Map<String,dynamic>>>(stream: NexoraClinicalStore.linkRequests(), builder: (context, snap) {
      if (snap.hasError) return const RehabCard(child: Text('تعذرت قراءة طلبات الربط'));
      if (!snap.hasData) return const Center(child: CircularProgressIndicator());
      if (snap.data!.docs.isEmpty) return const RehabCard(child: Text('لا توجد طلبات ربط جديدة.'));
      return Column(children: [for (final d in snap.data!.docs) Padding(padding: const EdgeInsets.only(bottom: 9), child: RehabCard(child: Column(children: [
        ListTile(title: const Text('مريض يطلب الانضمام'), subtitle: SelectableText('UID: ${d.id}')),
        FilledButton.icon(onPressed: () async {
          try { await NexoraClinicalStore.acceptPatient(d.id); if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم ربط المريض بحسابك'))); }
          catch (_) { if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تعذر قبول الطلب. تأكدي من أنه لم يرتبط بأخصائي آخر.'))); }
        }, icon: const Icon(Icons.check), label: const Text('قبول وإضافة المريض')),
      ])))]);
    }),
    const SizedBox(height: 24),
    const Text('مرضاي', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
    const SizedBox(height: 10),
    StreamBuilder<QuerySnapshot<Map<String,dynamic>>>(stream: RehabStore.assignedPatients(), builder: (context, snap) {
      if (snap.hasError) return const RehabCard(child: Text('تعذر تحميل المرضى'));
      if (!snap.hasData) return const Center(child: CircularProgressIndicator());
      if (snap.data!.docs.isEmpty) return const RehabCard(child: Text('لا يوجد مرضى مرتبطون بعد.'));
      return Column(children: [for (final d in snap.data!.docs) Padding(padding: const EdgeInsets.only(bottom: 9), child: RehabCard(child: ListTile(
        title: Text('${d.data()['displayName'] ?? 'مريض'}'), subtitle: const Text('السجل الطبي التجريبي والتقييم والخطة'), trailing: const Icon(Icons.chevron_left),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => NexoraPatientRecordPage(patientId: d.id, name: '${d.data()['displayName'] ?? 'مريض'}'))),
      )))]);
    }),
  ]))));
}

class NexoraPatientRecordPage extends StatefulWidget {
  const NexoraPatientRecordPage({super.key, required this.patientId, required this.name});
  final String patientId, name;
  @override State<NexoraPatientRecordPage> createState() => _NexoraPatientRecordPageState();
}
class _NexoraPatientRecordPageState extends State<NexoraPatientRecordPage> {
  final diagnosis = TextEditingController(), notes = TextEditingController();
  String joint = 'knee';
  bool ready = false, saving = false;
  @override void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    try {
      final d = await RehabStore.db.collection('users').doc(widget.patientId).collection('clinical').doc('profile').get();
      if (d.exists) { diagnosis.text = '${d.data()?['diagnosis'] ?? ''}'; notes.text = '${d.data()?['notes'] ?? ''}'; joint = '${d.data()?['joint'] ?? 'knee'}'; }
    } catch (_) { /* A failed fetch is also visible on save; never fabricate a record. */ }
    if (mounted) setState(() => ready = true);
  }
  @override void dispose() { diagnosis.dispose(); notes.dispose(); super.dispose(); }
  Future<void> _save() async {
    if (diagnosis.text.length > 180 || notes.text.length > 1200) return;
    setState(() => saving = true);
    try {
      await NexoraClinicalStore.saveClinicalProfile(widget.patientId, diagnosis: diagnosis.text, joint: joint, notes: notes.text);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('حُفظ الملف في Firebase')));
    } catch (_) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تعذر الحفظ. تأكدي من الصلاحيات.'))); }
    finally { if (mounted) setState(() => saving = false); }
  }
  @override Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: Text('ملف ${widget.name}')), body: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 760), child: !ready ? const Center(child: CircularProgressIndicator()) : ListView(padding: const EdgeInsets.all(18), children: [
    const DemoNote(message: 'ملف تجريبي. لا تُدخلوا معلومات حقيقية للمرضى أثناء العرض دون موافقات وسياسات حفظ طبية مناسبة.'),
    const SizedBox(height: 14),
    RehabCard(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text('البيانات السريرية: ${widget.name}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
      const SizedBox(height: 13),
      TextField(controller: diagnosis, maxLength: 180, decoration: const InputDecoration(labelText: 'التشخيص / وصف الإصابة')),
      const SizedBox(height: 9),
      DropdownButtonFormField<String>(value: joint, items: [for (final j in NexoraPlan.joints.entries) DropdownMenuItem(value: j.key, child: Text(j.value))], onChanged: (v) { if (v != null) setState(() => joint = v); }, decoration: const InputDecoration(labelText: 'المفصل المصاب')),
      const SizedBox(height: 9),
      TextField(controller: notes, maxLines: 3, maxLength: 1200, decoration: const InputDecoration(labelText: 'ملاحظات الأخصائي')),
      const SizedBox(height: 9),
      FilledButton.icon(onPressed: saving ? null : _save, icon: const Icon(Icons.save), label: const Text('حفظ ملف المريض')),
    ])),
    const SizedBox(height: 12),
    RehabCard(child: Column(children: [
      ListTile(leading: const Icon(Icons.monitor_heart_outlined), title: const Text('Assessment | تقييم ROM'), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => NexoraAssessmentPage(patientId: widget.patientId, patientName: widget.name)))),
      const Divider(),
      ListTile(leading: const Icon(Icons.edit_note), title: const Text('Treatment Plan | تعديل الخطة'), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => SpecialistCareEditor(patientId: widget.patientId, patientName: widget.name)))),
      const Divider(),
      ListTile(leading: const Icon(Icons.bar_chart), title: const Text('Progress Report | تقرير التقدم'), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => NexoraReportsPage(patientId: widget.patientId, patientName: widget.name)))),
      const Divider(),
      ListTile(leading: const Icon(Icons.message_outlined), title: const Text('Messages | الرسائل'), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => NexoraMessagesPage(patientId: widget.patientId, title: 'رسائل ${widget.name}')))),
    ])),
  ]))));
}
