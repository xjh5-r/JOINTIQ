import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'rehab_store.dart';
import 'rehab_theme.dart';
import 'nexora_plan.dart';
import 'package:url_launcher/url_launcher.dart';

class ExercisesPage extends StatelessWidget {
  const ExercisesPage({super.key});
  
  @override Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('تمارين اليوم')),
    body: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 680), child: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: NexoraPlan.watch(RehabStore.uid),
      builder: (context, planSnap) {
        if (planSnap.hasError) return const Center(child: Text('تعذر قراءة الخطة العلاجية.'));
        if (!planSnap.hasData) return const Center(child: CircularProgressIndicator());
        if (!planSnap.data!.exists) return const Padding(padding: EdgeInsets.all(20), child: DemoNote(message: 'لم يضع الأخصائي خطة تمارين لهذا الحساب بعد. لا تبدأي التمارين بناءً على أمثلة افتراضية.'));
        final plan = NexoraPlan.fromMap(planSnap.data!.data()!);
        final names = plan.exercises;
        final repeats = plan.repetitions.map((n) => '$n تكرار').toList();
        final dayKey = ['mon','tue','wed','thu','fri','sat','sun'][DateTime.now().weekday - 1];
        final isExerciseDay = plan.weekDays.contains(dayKey);
        final canExercise = isExerciseDay && plan.mode != 'splint';
        return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: RehabStore.todayStream(),
      builder: (context, snap) {
        if (snap.hasError) return const Center(child: Text('تعذر قراءة التمارين. تحققي من قواعد Firestore.'));
        if (!snap.hasData) return const Center(child: CircularProgressIndicator());
        final done = ((snap.data!.data()?['completed'] as List<dynamic>?) ?? []).whereType<num>().map((e) => e.toInt()).toSet();
        return ListView(padding: const EdgeInsets.all(18), children: [
          const Text('تماريني', style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          const DemoNote(message: 'التمارين ترد من الخطة التي يسجلها الأخصائي. سجّل/ي الإنجاز يدويًا؛ لا تعني علامة الإنجاز صحة الأداء أو سلامته.'),
          const SizedBox(height: 10),
          if (!canExercise) const DemoNote(message: 'اليوم ليس يوم تمارين في الخطة، أو أن الجبيرة في وضع التثبيت. راجعي تعليمات الأخصائي؛ لا تبدئي حركة غير مسموحة.'),
          const SizedBox(height: 14),
          RehabCard(child: Column(children: [Text('التمارين المسجلة: ${done.length} من 3'), const SizedBox(height: 10), LinearProgressIndicator(value: done.length / 3, minHeight: 10)])),
          const SizedBox(height: 14),
          for (var i = 0; i < names.length; i++) Padding(padding: const EdgeInsets.only(bottom: 12), child: RehabCard(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [CircleAvatar(backgroundColor: RehabTheme.pale, child: Text('${i+1}')), const SizedBox(width: 12), Expanded(child: Text(names[i], style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)))]),
            Padding(padding: const EdgeInsets.symmetric(vertical: 10), child: Text(repeats[i], style: const TextStyle(color: Colors.black54))),
            if (plan.videoUrls[i].startsWith('https://')) TextButton.icon(
              icon: const Icon(Icons.play_circle_outline), label: const Text('فتح فيديو التمرين'),
              onPressed: () async { final uri = Uri.tryParse(plan.videoUrls[i]); if (uri != null) await launchUrl(uri, mode: LaunchMode.externalApplication); },
            ),
            FilledButton.tonalIcon(onPressed: !canExercise ? null : () async {
              try { await RehabStore.toggleExercise(i, !done.contains(i)); }
              catch (_) { if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تعذر حفظ التمرين. تحققي من اتصال Firebase والصلاحيات.'))); }
            }, icon: Icon(done.contains(i) ? Icons.check_circle : Icons.radio_button_unchecked), label: Text(done.contains(i) ? 'مسجل — إلغاء' : 'تسجيل إنجاز التمرين')),
          ]))),
        ]);
      },
    );
      },
    ))),
  );
}
