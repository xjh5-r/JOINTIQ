import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';
import 'rehab_store.dart';
import 'rehab_theme.dart';

class OnlineSessionsPage extends StatefulWidget {
  const OnlineSessionsPage({super.key});
  @override State<OnlineSessionsPage> createState() => _OnlineSessionsPageState();
}
class _OnlineSessionsPageState extends State<OnlineSessionsPage> {
  DateTime? day;
  TimeOfDay? time;
  String type = 'جلسة مرئية';
  bool submitting = false;
  String? specialistId;
  Future<void> request() async {
    if (day == null || time == null) { _msg('اختاري التاريخ والوقت'); return; }
    final at = DateTime(day!.year, day!.month, day!.day, time!.hour, time!.minute);
    if (!at.isAfter(DateTime.now())) { _msg('اختاري وقتاً في المستقبل'); return; }
    if (specialistId == null || specialistId!.isEmpty) { _msg('لم يتم تعيين أخصائي للحساب بعد'); return; }
    setState(() => submitting = true);
    try { await RehabStore.requestAppointment(specialistId: specialistId!, at: at, kind: type); _msg('تم إرسال طلب الموعد للأخصائي، بانتظار الموافقة'); setState(() { day = null; time = null; }); }
    catch (_) { _msg('تعذر حفظ الموعد. راجعي قواعد Firestore والاتصال.'); }
    finally { if (mounted) setState(() => submitting = false); }
  }
  void _msg(String m) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m))); }
  @override Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('الجلسات والمواعيد')),
    body: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 700), child: ListView(padding: const EdgeInsets.all(18), children: [
      const Text('الاستشارات عن بُعد', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 25)),
      const SizedBox(height: 10),
      const DemoNote(message: 'تقديم الطلب لا يضمن تأكيد الموعد. لا تفتحي أي رابط اجتماع إلا بعد موافقة الأخصائي. جلسات الفيديو تُدار عبر رابط خدمة خارجية.'),
      const SizedBox(height: 16),
      StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(stream: RehabStore.db.collection('users').doc(RehabStore.uid).snapshots(), builder: (context, snap) {
        final id = snap.data?.data()?['assignedSpecialistId'];
        specialistId = id is String ? id : null;
        return RehabCard(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const Text('طلب موعد جديد', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          Text(specialistId == null || specialistId!.isEmpty ? 'لا يوجد أخصائي معيّن بعد' : 'الأخصائي مرتبط بحسابك', style: const TextStyle(color: RehabTheme.teal)),
          const SizedBox(height: 12),
          SegmentedButton<String>(segments: const [ButtonSegment(value: 'جلسة مرئية', label: Text('جلسة مرئية'), icon: Icon(Icons.videocam_outlined)), ButtonSegment(value: 'متابعة', label: Text('متابعة'), icon: Icon(Icons.calendar_today_outlined))], selected: {type}, onSelectionChanged: (v) => setState(() => type = v.first)),
          const SizedBox(height: 12),
          OutlinedButton.icon(onPressed: () async { final now=DateTime.now(); final picked=await showDatePicker(context: context, initialDate: now, firstDate: DateTime(now.year,now.month,now.day), lastDate: now.add(const Duration(days: 120))); if(picked != null) setState(() => day=picked); }, icon: const Icon(Icons.date_range), label: Text(day == null ? 'اختيار التاريخ' : '${day!.day}/${day!.month}/${day!.year}')),
          const SizedBox(height: 8),
          OutlinedButton.icon(onPressed: () async { final picked=await showTimePicker(context: context, initialTime: TimeOfDay.now()); if(picked != null) setState(() => time=picked); }, icon: const Icon(Icons.access_time), label: Text(time == null ? 'اختيار الوقت' : time!.format(context))),
          const SizedBox(height: 12),
          FilledButton(onPressed: submitting || specialistId == null || specialistId!.isEmpty ? null : request, child: Text(submitting ? 'جارٍ الإرسال...' : 'إرسال طلب الموعد')),
        ]));
      }),
      const SizedBox(height: 22),
      const Text('مواعيدي', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800)),
      const SizedBox(height: 12),
      StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(stream: RehabStore.patientAppointments(), builder: (context, snap) {
        if (snap.hasError) return const RehabCard(child: Text('تعذر قراءة المواعيد. تحققي من الصلاحيات.'));
        if (!snap.hasData) return const Center(child: CircularProgressIndicator());
        final docs = snap.data!.docs.toList()..sort((a,b) => (b.data()['startsAt'] as Timestamp).compareTo(a.data()['startsAt'] as Timestamp));
        if(docs.isEmpty) return const RehabCard(child: Text('لا توجد مواعيد حالياً'));
        return Column(children: [for(final doc in docs) Padding(padding: const EdgeInsets.only(bottom: 10), child: RehabCard(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.event, color: RehabTheme.teal), title: Text(_format(doc.data()['startsAt'] as Timestamp, context)), subtitle: Text('${doc.data()['kind']} • ${_status(doc.data()['status'] as String?)}')),
          if (doc.data()['status'] == 'approved' && (doc.data()['meetingUrl'] as String? ?? '').startsWith('https://')) OutlinedButton.icon(onPressed: () async { final url=Uri.tryParse(doc.data()['meetingUrl'] as String); if(url != null) await launchUrl(url, mode: LaunchMode.externalApplication); }, icon: const Icon(Icons.video_call), label: const Text('فتح رابط الجلسة')),
        ])))]);
      }),
    ]))),
  );
}
String _status(String? s) => switch(s) {'approved' => 'مؤكد', 'declined' => 'مرفوض', 'requested' => 'بانتظار الموافقة', _ => 'غير محدد'};
String _format(Timestamp timestamp, BuildContext context) {final d=timestamp.toDate(); return '${d.day}/${d.month}/${d.year} — ${TimeOfDay.fromDateTime(d).format(context)}';}
