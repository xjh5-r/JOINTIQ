import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'nexora_clinical_store.dart';
import 'nexora_plan.dart';
import 'rehab_theme.dart';

/// Clinician-only editor. Cloud Firestore rules enforce assignment and validation.
class SpecialistCareEditor extends StatefulWidget {
  const SpecialistCareEditor({super.key, required this.patientId, required this.patientName});
  final String patientId;
  final String patientName;
  @override State<SpecialistCareEditor> createState() => _SpecialistCareEditorState();
}
class _SpecialistCareEditorState extends State<SpecialistCareEditor> {
  String joint = 'knee', mode = 'splint';
  final minController = TextEditingController(text: '0');
  final maxController = TextEditingController(text: '0');
  final notes = TextEditingController();
  final sessionTarget = TextEditingController(text: '0');
  final titles = List.generate(3, (i) => TextEditingController(text: NexoraPlan.exampleExercises[i]));
  final counts = List.generate(3, (_) => TextEditingController(text: '0'));
  final videos = List.generate(3, (_) => TextEditingController());
  final selectedDays = <String>{...NexoraPlan.days.keys};
  bool loading = true, saving = false;

  @override void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    try {
      final doc = await NexoraPlan.reference(widget.patientId).get();
      if (doc.exists) {
        final plan = NexoraPlan.fromMap(doc.data()!);
        joint = plan.joint; mode = plan.mode;
        minController.text = plan.romMin.toStringAsFixed(0);
        maxController.text = plan.romMax.toStringAsFixed(0);
        notes.text = plan.instructions;
        sessionTarget.text = '${plan.sessionsTarget}';
        selectedDays..clear()..addAll(plan.weekDays);
        for (var i = 0; i < 3; i++) {
          titles[i].text = plan.exercises[i];
          counts[i].text = '${plan.repetitions[i]}';
          videos[i].text = plan.videoUrls[i];
        }
      }
    } catch (_) { if (mounted) _error('تعذر قراءة الخطة. تأكدي من الصلاحيات.'); }
    finally { if (mounted) setState(() => loading = false); }
  }
  @override void dispose() {
    minController.dispose(); maxController.dispose(); notes.dispose(); sessionTarget.dispose();
    for (final c in [...titles, ...counts, ...videos]) { c.dispose(); }
    super.dispose();
  }
  void _error(String message) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message))); }
  bool _validVideo(String value) {
    if (value.isEmpty) return true;
    final uri = Uri.tryParse(value);
    return uri != null && uri.scheme == 'https' && uri.host.isNotEmpty && value.length <= 500;
  }
  Future<void> _save() async {
    if (saving) return;
    final min = double.tryParse(minController.text.trim());
    final max = double.tryParse(maxController.text.trim());
    final reps = counts.map((c) => int.tryParse(c.text.trim())).toList();
    final names = titles.map((c) => c.text.trim()).toList();
    final links = videos.map((c) => c.text.trim()).toList();
    final target = int.tryParse(sessionTarget.text.trim());
    if (min == null || max == null || min < -180 || max > 180 || min > max || max < -180 || min > 180) {
      _error('أدخلي حدود الحركة بين -180 و180 والحد الأدنى أصغر من الأعلى'); return;
    }
    if (reps.any((n) => n == null || n < 0 || n > 100) ||
        names.any((n) => n.isEmpty || n.length > 100) ||
        links.any((u) => !_validVideo(u)) ||
        notes.text.length > 1200 ||
        target == null || target < 0 || target > 100 || selectedDays.isEmpty) {
      _error('راجعي أسماء التمارين والفيديوهات HTTPS والتكرارات 0–100 وأيام الأسبوع والجلسات'); return;
    }
    setState(() => saving = true);
    try {
      await NexoraPlan.save(widget.patientId, NexoraPlan(
        joint: joint, mode: mode, romMin: min, romMax: max,
        instructions: notes.text.trim(), exercises: names, repetitions: reps.cast<int>(),
        videoUrls: links, weekDays: selectedDays.toList(), sessionsTarget: target,
      ));
      _error('حُفظت الخطة الأسبوعية في Firebase. يجب ضبط المفصلة الميكانيكية بشكل منفصل.');
    } catch (_) { _error('تعذر الحفظ. تأكدي من ربط المريض بك ومن قواعد Firestore.'); }
    finally { if (mounted) setState(() => saving = false); }
  }
  Future<void> _pickExercise(int index) async {
    final selected = await showDialog<Map<String, dynamic>>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('اختاري من مكتبة التمارين'),
      content: SizedBox(width: 480, height: 360, child: StreamBuilder<QuerySnapshot<Map<String,dynamic>>>(
        stream: NexoraClinicalStore.exerciseLibrary(), builder: (context, snap) {
          if (snap.hasError) return const Center(child: Text('تعذر قراءة المكتبة'));
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          if (snap.data!.docs.isEmpty) return const Center(child: Text('المكتبة فارغة. أضيفي تمارين من Exercise Library أولاً.'));
          return ListView(children: [for (final d in snap.data!.docs) ListTile(
            title: Text('${d.data()['title'] ?? ''}'),
            subtitle: Text(NexoraPlan.joints['${d.data()['joint']}'] ?? ''),
            onTap: () => Navigator.pop(ctx, d.data()),
          )]);
        },
      )),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إغلاق'))],
    ));
    if (selected != null && mounted) setState(() {
      titles[index].text = '${selected['title'] ?? ''}';
      videos[index].text = '${selected['videoUrl'] ?? ''}';
    });
  }
  @override Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('Treatment Plan | ${widget.patientName}')),
    body: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 800), child: loading ? const Center(child: CircularProgressIndicator()) : ListView(padding: const EdgeInsets.all(18), children: [
      const DemoNote(message: 'هذه إعدادات خطة رقمية فقط؛ لا تُغيّر حركة الجبيرة الحقيقية. يجب ضبط مفصلة الأمان الفيزيائية على يد متخصص.'),
      const SizedBox(height: 15),
      RehabCard(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const Text('خطة العلاج الأسبوعية', style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(initialValue: joint, decoration: const InputDecoration(labelText: 'المفصل المصاب'), items: [for (final j in NexoraPlan.joints.entries) DropdownMenuItem(value: j.key, child: Text(j.value))], onChanged: (v) { if (v != null) setState(() => joint = v); }),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(initialValue: mode, decoration: const InputDecoration(labelText: 'وضع الجبيرة'), items: [for (final m in NexoraPlan.modes.entries) DropdownMenuItem(value: m.key, child: Text(m.value))], onChanged: (v) { if (v != null) setState(() => mode = v); }),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: TextField(controller: minController, keyboardType: const TextInputType.numberWithOptions(signed: true), decoration: const InputDecoration(labelText: 'أدنى ROM °'))),
          const SizedBox(width: 10),
          Expanded(child: TextField(controller: maxController, keyboardType: const TextInputType.numberWithOptions(signed: true), decoration: const InputDecoration(labelText: 'أقصى ROM °'))),
        ]),
        const SizedBox(height: 15),
        const Text('أيام أداء التمارين', style: TextStyle(fontWeight: FontWeight.bold)),
        Wrap(spacing: 6, runSpacing: 6, children: [for (final d in NexoraPlan.days.entries) FilterChip(
          label: Text(d.value), selected: selectedDays.contains(d.key), onSelected: (v) => setState(() { if (v) { selectedDays.add(d.key); } else { selectedDays.remove(d.key); } }),
        )]),
        const SizedBox(height: 10),
        TextField(controller: sessionTarget, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'إجمالي الجلسات المستهدفة (0–100)')),
        const SizedBox(height: 12),
        TextField(controller: notes, maxLength: 1200, maxLines: 3, decoration: const InputDecoration(labelText: 'تعليمات عامة للمريض')),
      ])),
      const SizedBox(height: 14),
      RehabCard(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const Text('التمارين والفيديوهات', style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        for (var i = 0; i < 3; i++) Padding(padding: const EdgeInsets.only(bottom: 14), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [Expanded(child: Text('التمرين ${i+1}', style: const TextStyle(fontWeight: FontWeight.bold))), TextButton.icon(onPressed: () => _pickExercise(i), icon: const Icon(Icons.video_library_outlined), label: const Text('اختيار من المكتبة'))]),
          TextField(controller: titles[i], maxLength: 100, decoration: const InputDecoration(labelText: 'اسم التمرين')),
          const SizedBox(height: 6),
          TextField(controller: counts[i], keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'التكرارات (0–100)')),
          const SizedBox(height: 6),
          TextField(controller: videos[i], keyboardType: TextInputType.url, decoration: const InputDecoration(labelText: 'رابط فيديو HTTPS (اختياري)')),
          const Divider(height: 20),
        ])),
      ])),
      const SizedBox(height: 16),
      FilledButton.icon(onPressed: saving ? null : _save, icon: const Icon(Icons.save_outlined), label: Text(saving ? 'جارٍ الحفظ...' : 'حفظ الخطة الأسبوعية')),
      const SizedBox(height: 20),
    ]))),
  );
}
