import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'nexora_clinical_store.dart';
import 'nexora_plan.dart';
import 'rehab_store.dart';
import 'rehab_theme.dart';

/// Real report of *entered* assessments and self-reported exercise completion.
/// No live measurements are invented.
class NexoraReportsPage extends StatefulWidget {
  const NexoraReportsPage({super.key, required this.patientId, required this.patientName, this.patientView = false});
  final String patientId, patientName;
  final bool patientView;
  @override State<NexoraReportsPage> createState() => _NexoraReportsPageState();
}
class _NexoraReportsPageState extends State<NexoraReportsPage> {
  int period = 7;
  @override Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: Text(widget.patientView ? 'My Progress | تقدمي' : 'Progress Reports | ${widget.patientName}')), body: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 850), child: ListView(padding: const EdgeInsets.all(18), children: [
    const DemoNote(message: 'التقارير مبنية على إنجاز التمارين المسجّل ذاتياً وتقييم ROM المدخل يدوياً من الأخصائي، وليست قياسات طبية آلية أو تشخيصاً.'),
    const SizedBox(height: 15),
    SegmentedButton<int>(segments: const [ButtonSegment(value: 7, label: Text('أسبوعي')), ButtonSegment(value: 30, label: Text('شهري'))], selected: {period}, onSelectionChanged: (v) => setState(() => period = v.first)),
    const SizedBox(height: 17),
    StreamBuilder<QuerySnapshot<Map<String,dynamic>>>(stream: RehabStore.db.collection('users').doc(widget.patientId).collection('days').orderBy(FieldPath.documentId, descending: true).limit(40).snapshots(), builder: (context, snap) {
     if (snap.hasError) {
  debugPrint('REPORT ERROR: ${snap.error}');
  return const RehabCard(
    child: Text('تعذر قراءة إنجاز التمارين. تحققي من الصلاحيات.'),
  );
}
      if (!snap.hasData) return const Center(child: CircularProgressIndicator());
      final cutoff = DateTime.now().subtract(Duration(days: period - 1));
      final cutoffKey = RehabStore.dayKey(DateTime(cutoff.year, cutoff.month, cutoff.day));
      final days = snap.data!.docs.where((d) => d.id.compareTo(cutoffKey) >= 0).toList();
      final completed = days.fold<int>(0, (total, d) => total + ((d.data()['completed'] as List<dynamic>?) ?? []).length.clamp(0, 3).toInt());
      final percentage = days.isEmpty ? 0 : (completed / (days.length * 3) * 100).round();
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        RehabCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('إنجاز التمارين', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text('$percentage%', style: const TextStyle(fontSize: 38, fontWeight: FontWeight.w800, color: RehabTheme.teal)),
          LinearProgressIndicator(value: percentage / 100, minHeight: 11),
          const SizedBox(height: 10),
          Text('المسجل: $completed تمرينًا في ${days.length} يومًا به تسجيل خلال آخر $period يومًا.'),
          const Text('الأيام غير المسجلة غير محتسبة في النسبة؛ لا يمكن الجزم بالالتزام الكامل.', style: TextStyle(fontSize: 12, color: Colors.black54)),
        ])),
        const SizedBox(height: 12),
        if (days.isEmpty) const RehabCard(child: Text('لا يوجد تسجيل للتمارين في الفترة المحددة.')),
        for (final d in days) Padding(padding: const EdgeInsets.only(bottom: 7), child: RehabCard(child: ListTile(
          leading: const Icon(Icons.task_alt, color: RehabTheme.teal),
          title: Text('يوم ${d.id}'),
          subtitle: Text('${((d.data()['completed'] as List<dynamic>?) ?? []).length} من 3 تمارين'),
          trailing: SizedBox(width: 85, child: LinearProgressIndicator(value: (((d.data()['completed'] as List<dynamic>?) ?? []).length.clamp(0,3)) / 3)),
        ))),
      ]);
    }),
    const SizedBox(height: 24),
    const Text('ROM | تطور المفصل', style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
    const SizedBox(height: 12),
    StreamBuilder<QuerySnapshot<Map<String,dynamic>>>(stream: NexoraClinicalStore.assessments(widget.patientId), builder: (context, snap) {
      if (snap.hasError) return const RehabCard(child: Text('تعذر تحميل تقييمات ROM'));
      if (!snap.hasData) return const Center(child: CircularProgressIndicator());
      final records = snap.data!.docs.where((d) => d.data()['recordedAt'] is Timestamp).toList();
      if (records.isEmpty) return const RehabCard(child: Text('لم يسجّل الأخصائي تقييم ROM حتى الآن.'));
      final latest = records.first.data();
      final joint = latest['joint'];
      final olderSameJoint = records.where((d) => d.data()['joint'] == joint).toList();
      final lastFlex = (latest['flexion'] as num?)?.toDouble();
      final firstFlex = olderSameJoint.length > 1 ? (olderSameJoint.last.data()['flexion'] as num?)?.toDouble() : null;
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        RehabCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('آخر تقييم: ${NexoraPlan.joints[joint] ?? joint}', style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text('الثني: ${latest['flexion']}°    البسط: ${latest['extension']}°'),
          if (lastFlex != null && firstFlex != null) Text('الفرق في زاوية الثني المسجلة: ${(lastFlex - firstFlex).toStringAsFixed(1)}° من أول تقييم لنفس المفصل'),
          const SizedBox(height: 5),
          Text('عدد التقييمات: ${records.length}', style: const TextStyle(color: Colors.black54)),
        ])),
        const SizedBox(height: 10),
        for (final d in records.take(10)) Padding(padding: const EdgeInsets.only(bottom: 7), child: RehabCard(child: ListTile(
          leading: const Icon(Icons.straighten, color: RehabTheme.teal),
          title: Text('${NexoraPlan.joints[d.data()['joint']] ?? d.data()['joint']} • ثني ${d.data()['flexion']}°'),
          subtitle: Text(_date(d.data()['recordedAt'] as Timestamp)),
          trailing: Text('بسط ${d.data()['extension']}°'),
        ))),
      ]);
    }),
  ]))));
}
String _date(Timestamp value) { final d = value.toDate(); return '${d.day}/${d.month}/${d.year}'; }
