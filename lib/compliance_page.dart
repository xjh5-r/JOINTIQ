import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'rehab_store.dart';
import 'rehab_theme.dart';
class CompliancePage extends StatelessWidget {
  const CompliancePage({super.key});
  @override Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('متابعة الالتزام')),
    body: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 680), child: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: RehabStore.todayStream(), builder: (context, snapshot) {
        if (snapshot.hasError) return const Center(child: Text('تعذر قراءة الالتزام من Firebase'));
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final done = ((snapshot.data!.data()?['completed'] as List<dynamic>?) ?? []).whereType<num>().length.clamp(0, 3);
        return ListView(padding: const EdgeInsets.all(18), children: [
          const Text('تقدمك اليوم', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800)),
          const SizedBox(height: 16),
          RehabCard(child: Column(children: [const Icon(Icons.donut_large_outlined, size: 55, color: RehabTheme.teal), const SizedBox(height: 10), Text('${(done / 3 * 100).round()}%', style: const TextStyle(fontSize: 44, fontWeight: FontWeight.w800, color: RehabTheme.teal)), const Text('نسبة التمارين المسجلة يدوياً'), const SizedBox(height: 14), LinearProgressIndicator(value: done / 3, minHeight: 12)])),
          const SizedBox(height: 14),
          RehabCard(child: Column(children: [ListTile(title: const Text('التمارين المطلوبة'), trailing: const Text('3')), ListTile(title: const Text('المنجزة'), trailing: Text('$done')), ListTile(title: const Text('المتبقية'), trailing: Text('${3-done}'))])),
          const SizedBox(height: 14),
          const DemoNote(message: 'هذا مؤشر تسجيل ذاتي وليس حكماً على الالتزام السريري أو جودة أداء التمرين.'),
        ]);
      },
    ))),
  );
}
