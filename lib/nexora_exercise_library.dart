import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';
import 'nexora_clinical_store.dart';
import 'nexora_plan.dart';
import 'rehab_theme.dart';

/// A clinician-curated collection of *links* to video instructions, not an upload service.
class NexoraExerciseLibraryPage extends StatefulWidget {
  const NexoraExerciseLibraryPage({super.key});
  @override State<NexoraExerciseLibraryPage> createState() => _NexoraExerciseLibraryPageState();
}
class _NexoraExerciseLibraryPageState extends State<NexoraExerciseLibraryPage> {
  final title = TextEditingController(), video = TextEditingController(), instructions = TextEditingController();
  String joint = 'knee';
  bool saving = false;
  @override void dispose() { title.dispose(); video.dispose(); instructions.dispose(); super.dispose(); }
  Future<void> save() async {
    final name = title.text.trim(); final url = video.text.trim();
    final parsed = Uri.tryParse(url);
    if (name.isEmpty || name.length > 100 || instructions.text.length > 1000 || (url.isNotEmpty && (parsed == null || parsed.scheme != 'https' || parsed.host.isEmpty || url.length > 500))) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('أدخلي اسماً لا يتجاوز 100 حرف ورابط HTTPS صالحاً، أو اتركي الرابط فارغاً'))); return;
    }
    setState(() => saving = true);
    try {
      await NexoraClinicalStore.addExercise(title: name, joint: joint, instructions: instructions.text, videoUrl: url);
      if (mounted) { title.clear(); video.clear(); instructions.clear(); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('أُضيف التمرين إلى مكتبتك'))); }
    } catch (_) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تعذر حفظ التمرين. تحققي من قواعد Firebase.'))); }
    finally { if (mounted) setState(() => saving = false); }
  }
  @override Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('Exercise Library | مكتبة التمارين')), body: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 800), child: ListView(padding: const EdgeInsets.all(18), children: [
    const DemoNote(message: 'روابط الفيديو تُضاف يدوياً من الأخصائي. تأكدي من مناسبة المصدر ومن حقوق استخدام الفيديو، ولا تعتبر قائمة التمارين وصفة علاج تلقائية.'),
    const SizedBox(height: 14),
    RehabCard(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const Text('إضافة تمرين وفيديو', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 20)),
      const SizedBox(height: 13),
      TextField(controller: title, maxLength: 100, decoration: const InputDecoration(labelText: 'اسم التمرين')),
      DropdownButtonFormField<String>(value: joint, decoration: const InputDecoration(labelText: 'المفصل'), items: [for (final j in NexoraPlan.joints.entries) DropdownMenuItem(value: j.key, child: Text(j.value))], onChanged: (v) { if (v != null) setState(() => joint = v); }),
      const SizedBox(height: 10),
      TextField(controller: video, keyboardType: TextInputType.url, decoration: const InputDecoration(labelText: 'رابط فيديو HTTPS (اختياري)')),
      const SizedBox(height: 10),
      TextField(controller: instructions, maxLength: 1000, maxLines: 3, decoration: const InputDecoration(labelText: 'تعليمات أداء التمرين')),
      FilledButton.icon(onPressed: saving ? null : save, icon: const Icon(Icons.add), label: Text(saving ? 'جارٍ الحفظ...' : 'إضافة للمكتبة')),
    ])),
    const SizedBox(height: 21),
    const Text('التمارين المحفوظة', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800)),
    const SizedBox(height: 10),
    StreamBuilder<QuerySnapshot<Map<String,dynamic>>>(stream: NexoraClinicalStore.exerciseLibrary(), builder: (context, snap) {
      if (snap.hasError) return const RehabCard(child: Text('تعذر قراءة المكتبة من Firebase'));
      if (!snap.hasData) return const Center(child: CircularProgressIndicator());
      if (snap.data!.docs.isEmpty) return const RehabCard(child: Text('مكتبتك فارغة، أضيفي أول تمرين.'));
      return Column(children: [for (final d in snap.data!.docs) Padding(padding: const EdgeInsets.only(bottom: 9), child: RehabCard(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text('${d.data()['title']}', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
        Text('${NexoraPlan.joints[d.data()['joint']] ?? ''}'),
        if ('${d.data()['instructions'] ?? ''}'.isNotEmpty) Text('${d.data()['instructions']}'),
        Row(children: [
          if ('${d.data()['videoUrl'] ?? ''}'.startsWith('https://')) TextButton.icon(onPressed: () async { final uri = Uri.tryParse('${d.data()['videoUrl']}'); if (uri != null) await launchUrl(uri, mode: LaunchMode.externalApplication); }, icon: const Icon(Icons.play_circle_outline), label: const Text('عرض الفيديو')),
          const Spacer(),
          IconButton(tooltip: 'حذف من المكتبة', onPressed: () async {
            try { await NexoraClinicalStore.deleteExercise(d.id); }
            catch (_) { if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تعذر الحذف'))); }
          }, icon: const Icon(Icons.delete_outline)),
        ]),
      ])))]);
    }),
  ]))));
}
