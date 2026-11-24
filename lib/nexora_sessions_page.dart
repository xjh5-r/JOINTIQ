import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'nexora_clinical_store.dart';
import 'rehab_store.dart';
import 'rehab_theme.dart';

/// Specialist-side session queue; completion is a clinician action.
class NexoraSpecialistSessionsPage extends StatelessWidget {
  const NexoraSpecialistSessionsPage({super.key});
  @override Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('Sessions | الجلسات')), body: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 820), child: StreamBuilder<QuerySnapshot<Map<String,dynamic>>>(stream: RehabStore.specialistAppointments(), builder: (context, snap) {
    if (snap.hasError) return const Center(child: Text('تعذر جلب الجلسات من Firebase'));
    if (!snap.hasData) return const Center(child: CircularProgressIndicator());
    final docs = snap.data!.docs.toList()..sort((a, b) {
      final at = a.data()['startsAt']; final bt = b.data()['startsAt'];
      if (at is! Timestamp || bt is! Timestamp) return 0;
      return bt.compareTo(at);
    });
    final done = docs.where((d) => d.data()['status'] == 'completed').length;
    final approved = docs.where((d) => d.data()['status'] == 'approved').length;
    final pending = docs.where((d) => d.data()['status'] == 'requested').length;
    return ListView(padding: const EdgeInsets.all(18), children: [
      const DemoNote(message: 'هذه الجلسات مأخوذة من طلبات المواعيد المسجّلة فعلياً في Firebase. يُحدد الأخصائي إن كانت الجلسة قد أُنجزت؛ لا يُكتشف الإنجاز تلقائياً.'),
      const SizedBox(height: 12),
      RehabCard(child: Wrap(spacing: 20, runSpacing: 8, children: [Text('منجزة: $done'), Text('مؤكدة: $approved'), Text('بانتظار الرد: $pending')])),
      const SizedBox(height: 13),
      if (docs.isEmpty) const RehabCard(child: Text('لا يوجد مواعيد بعد.')),
      for (final d in docs) Padding(padding: const EdgeInsets.only(bottom: 10), child: RehabCard(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text('معرّف المريض: ${d.data()['patientId']}', style: const TextStyle(color: Colors.black54, fontSize: 12)),
        const SizedBox(height: 7),
        Text('${d.data()['kind']} • ${_date(d.data()['startsAt'])}', style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        Text('الحالة: ${statusLabel('${d.data()['status']}')}'),
        const SizedBox(height: 8),
        if (d.data()['status'] == 'requested') Wrap(spacing: 9, runSpacing: 8, children: [
          FilledButton(onPressed: () => _approve(context, d.id), child: const Text('تأكيد الموعد')),
          OutlinedButton(onPressed: () => _change(context, d.id, 'declined'), child: const Text('رفض')),
        ]),
        if (d.data()['status'] == 'approved') OutlinedButton.icon(onPressed: () => _markComplete(context, d.id), icon: const Icon(Icons.check_circle_outline), label: const Text('تعليم الجلسة كمنجزة')),
        if ('${d.data()['meetingUrl'] ?? ''}'.startsWith('https://')) SelectableText('رابط الجلسة: ${d.data()['meetingUrl']}'),
      ]))),
    ]);
  }))));
}
Future<void> _change(BuildContext context, String id, String status, {String url = ''}) async {
  try { await RehabStore.respondToAppointment(id, status, meetingUrl: url); if (context.mounted) _toast(context, 'تم تحديث الموعد'); }
  catch (_) { if (context.mounted) _toast(context, 'تعذر تعديل الموعد'); }
}
Future<void> _approve(BuildContext context, String id) async {
  final input = TextEditingController();
  final url = await showDialog<String>(context: context, builder: (ctx) => AlertDialog(
    title: const Text('تأكيد الجلسة'),
    content: TextField(controller: input, decoration: const InputDecoration(labelText: 'رابط HTTPS للاجتماع (اختياري)')),
    actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')), FilledButton(onPressed: () => Navigator.pop(ctx, input.text.trim()), child: const Text('تأكيد'))],
  ));
  // Do not dispose while dialog widget may still be transitioning.
  if (!context.mounted || url == null) return;
  final parsed = Uri.tryParse(url);
  if (url.isNotEmpty && (parsed == null || parsed.scheme != 'https' || parsed.host.isEmpty)) { _toast(context, 'رابط الاجتماع يجب أن يكون HTTPS'); return; }
  await _change(context, id, 'approved', url: url);
}
Future<void> _markComplete(BuildContext context, String id) async {
  try { await NexoraClinicalStore.completeSession(id); if (context.mounted) _toast(context, 'سُجلت الجلسة كمنجزة'); }
  catch (_) { if (context.mounted) _toast(context, 'تعذر تسجيل إنجاز الجلسة'); }
}
void _toast(BuildContext context, String msg) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
String statusLabel(String value) => switch (value) { 'requested' => 'بانتظار الموافقة', 'approved' => 'مؤكدة', 'declined' => 'مرفوضة', 'completed' => 'منجزة', _ => 'غير محددة' };
String _date(dynamic value) { if (value is! Timestamp) return 'غير محدد'; final d = value.toDate(); return '${d.day}/${d.month}/${d.year} ${d.hour.toString().padLeft(2,'0')}:${d.minute.toString().padLeft(2,'0')}'; }
