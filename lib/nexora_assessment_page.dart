import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'nexora_clinical_store.dart';
import 'nexora_plan.dart';
import 'rehab_theme.dart';

class NexoraAssessmentPage extends StatefulWidget {
  const NexoraAssessmentPage({super.key, required this.patientId, required this.patientName});
  final String patientId, patientName;
  @override State<NexoraAssessmentPage> createState() => _NexoraAssessmentPageState();
}
class _NexoraAssessmentPageState extends State<NexoraAssessmentPage> {
  final flexion = TextEditingController(), extension = TextEditingController(), notes = TextEditingController();
  String joint = 'knee';
  bool saving = false;
  @override void dispose() { flexion.dispose(); extension.dispose(); notes.dispose(); super.dispose(); }
  Future<void> save() async {
    final flex = double.tryParse(flexion.text.trim());
    final ext = double.tryParse(extension.text.trim());
    if (flex == null || ext == null || flex < 0 || flex > 180 || ext < -180 || ext > 180 || notes.text.length > 1000) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('أدخلي زاوية ثني 0–180 وبسط -180–180 وملاحظات لا تتجاوز 1000 حرف'))); return;
    }
    setState(() => saving = true);
    try {
      await NexoraClinicalStore.addAssessment(widget.patientId, joint: joint, flexion: flex, extension: ext, notes: notes.text);
      if (mounted) {
        flexion.clear(); extension.clear(); notes.clear();
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم حفظ تقييم ROM؛ القياس مسجل يدوياً وليس من الحساسات')));
      }
    } catch (_) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تعذر حفظ التقييم. تحققي من Firestore.'))); }
    finally { if (mounted) setState(() => saving = false); }
  }
  @override Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: Text('Assessment | ${widget.patientName}')), body: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 770), child: ListView(padding: const EdgeInsets.all(18), children: [
    const DemoNote(message: 'ROM هنا قيم يدخلها أخصائي تجريبي يدوياً من تقييمه. ليست قراءات لحظية أو تشخيصاً تلقائياً من الجبيرة.'),
    const SizedBox(height: 14),
    RehabCard(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const Text('تقييم مفصل جديد', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800)),
      const SizedBox(height: 12),
      DropdownButtonFormField<String>(value: joint, items: [for (final j in NexoraPlan.joints.entries) DropdownMenuItem(value: j.key, child: Text(j.value))], onChanged: (v) { if (v != null) setState(() => joint = v); }, decoration: const InputDecoration(labelText: 'المفصل')),
      const SizedBox(height: 10),
      Row(children: [
        Expanded(child: TextField(controller: flexion, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Flexion / الثني (°)'))),
        const SizedBox(width: 9),
        Expanded(child: TextField(controller: extension, keyboardType: const TextInputType.numberWithOptions(signed: true, decimal: true), decoration: const InputDecoration(labelText: 'Extension / البسط (°)'))),
      ]),
      const SizedBox(height: 10),
      TextField(controller: notes, maxLength: 1000, maxLines: 3, decoration: const InputDecoration(labelText: 'ملاحظات التقييم')),
      const SizedBox(height: 10),
      FilledButton.icon(onPressed: saving ? null : save, icon: const Icon(Icons.save_outlined), label: Text(saving ? 'جارٍ الحفظ...' : 'حفظ التقييم')),
    ])),
    const SizedBox(height: 22),
    const Text('سجل التقييمات', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800)),
    const SizedBox(height: 10),
    StreamBuilder<QuerySnapshot<Map<String,dynamic>>>(stream: NexoraClinicalStore.assessments(widget.patientId), builder: (context, snap) {
      if (snap.hasError) return const RehabCard(child: Text('تعذر عرض التقييمات. تأكدي من القواعد والصلاحيات.'));
      if (!snap.hasData) return const Center(child: CircularProgressIndicator());
      if (snap.data!.docs.isEmpty) return const RehabCard(child: Text('لا يوجد تقييم ROM مسجل بعد.'));
      return Column(children: [for (final d in snap.data!.docs) Padding(padding: const EdgeInsets.only(bottom: 9), child: RehabCard(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text('${NexoraPlan.joints[d.data()['joint']] ?? d.data()['joint']} • ${_date(d.data()['recordedAt'])}', style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 5),
        Text('ثني: ${d.data()['flexion']}°   |   بسط: ${d.data()['extension']}°'),
        if ('${d.data()['notes'] ?? ''}'.isNotEmpty) Text('${d.data()['notes']}', style: const TextStyle(color: Colors.black54)),
      ])))]);
    }),
  ]))));
}
String _date(dynamic value) { if (value is! Timestamp) return 'قيد المزامنة'; final d = value.toDate(); return '${d.day}/${d.month}/${d.year}'; }
