import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'nexora_plan.dart';
import 'rehab_store.dart';
import 'rehab_theme.dart';

class PatientPlanPage extends StatelessWidget {
  const PatientPlanPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('خطتي العلاجية')),
    body: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 730), child:
      StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: NexoraPlan.watch(RehabStore.uid),
        builder: (context, snap) {
          if (snap.hasError) return const Center(child: Text('تعذر تحميل خطة الأخصائي؛ راجعي صلاحيات Firebase.'));
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          if (!snap.data!.exists) return ListView(padding: const EdgeInsets.all(20), children: const [
            DemoNote(message: 'ما أضاف الأخصائي خطة علاجية لهذا الحساب بعد. لا يُسمح بضبط وضع الجبيرة أو زواياها من جهة المريض.'),
          ]);
          final plan = NexoraPlan.fromMap(snap.data!.data()!);
          return ListView(padding: const EdgeInsets.all(20), children: [
            const DemoNote(message: 'الحدود هنا توصيات مسجلة في التطبيق، وليست آلية تثبيت للجبيرة. يلزم ضبط المفصلة الميكانيكية بواسطة مختص.'),
            const SizedBox(height: 16),
            RehabCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('الخطة النشطة', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
              const SizedBox(height: 13),
              _item(Icons.accessibility_new, 'المفصل', NexoraPlan.joints[plan.joint] ?? plan.joint),
              _item(Icons.tune, 'وضع الجبيرة', NexoraPlan.modes[plan.mode] ?? plan.mode),
              _item(Icons.straighten, 'نطاق الحركة المسجل', '${plan.romMin.toStringAsFixed(0)}° إلى ${plan.romMax.toStringAsFixed(0)}°'),
              const SizedBox(height: 12),
              const Text('تعليمات الأخصائي', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              Text(plan.instructions.isEmpty ? 'لا توجد تعليمات إضافية.' : plan.instructions),
            ])),
            const SizedBox(height: 16),
            const Text('تمارين موصوفة', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
            const SizedBox(height: 10),
            for(var i=0; i<plan.exercises.length; i++) Padding(padding: const EdgeInsets.only(bottom: 10), child: RehabCard(child: ListTile(
              leading: CircleAvatar(backgroundColor: RehabTheme.pale, child: Text('${i+1}')),
              title: Text(plan.exercises[i]),
              subtitle: Text('عدد التكرارات المحدد: ${plan.repetitions[i]}'),
            ))),
            const SizedBox(height: 10),
            const DemoNote(message: 'الخطة تُحدَّد بواسطة أخصائي مؤهل. لا تستخدم القياسات الرقمية وحدها لاستنتاج أمان الحركة أو التوقف عن استخدام الجبيرة.'),
          ]);
        },
      ),
    )),
  );
  Widget _item(IconData icon, String label, String value) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(children: [Icon(icon, color: RehabTheme.teal), const SizedBox(width: 10), Expanded(child: Text(label)), Flexible(child: Text(value, style: const TextStyle(fontWeight: FontWeight.bold)))]),
  );
}
