import 'package:flutter/material.dart';

// Smart Rehab specialist demo screens converted from HTML/CSS/JS.
// All names, dates, and numbers are fictional example data.
const _blue = Color(0xFF157E91);
const _bg = Color(0xFFF5F8FA);

class _Frame extends StatelessWidget {
  const _Frame({required this.title, required this.children});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(title: Text(title), backgroundColor: _blue, foregroundColor: Colors.white),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(padding: const EdgeInsets.all(16), children: [
            const _Notice(),
            const SizedBox(height: 14),
            ...children,
          ]),
        ),
      ),
    ),
  );
}

class _Notice extends StatelessWidget {
  const _Notice();
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(color: const Color(0xFFFFF3DF), borderRadius: BorderRadius.circular(12)),
    child: const Text('نسخة توضيحية: جميع الأسماء والقياسات والمواعيد افتراضية. لا تُستخدَم لاتخاذ قرارات علاجية أو لتسجيل بيانات مرضى حقيقيين.', style: TextStyle(fontSize: 12)),
  );
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});
  final String title;
  final Widget child;
  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 14),
    elevation: 0,
    color: Colors.white,
    child: Padding(padding: const EdgeInsets.all(18), child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [Text(title, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: Color(0xFF173F65))), const SizedBox(height: 14), child],
    )),
  );
}

class _Stat extends StatelessWidget {
  const _Stat(this.name, this.value, {this.icon = Icons.analytics_outlined});
  final String name;
  final String value;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Card(
    elevation: 0, color: Colors.white,
    child: Padding(padding: const EdgeInsets.all(16), child: Row(children: [
      Icon(icon, color: _blue, size: 28), const SizedBox(width: 12),
      Expanded(child: Text(name, style: const TextStyle(color: Colors.black54))),
      Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: _blue)),
    ])),
  );
}

class _Go extends StatelessWidget {
  const _Go(this.label, this.destination);
  final String label;
  final Widget destination;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: SizedBox(width: double.infinity, child: OutlinedButton.icon(
      onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => destination)),
      icon: const Icon(Icons.arrow_back),
      label: Text(label),
    )),
  );
}

class SpecialistDashboardPage extends StatelessWidget {
  const SpecialistDashboardPage({super.key});
  @override
  Widget build(BuildContext context) => _Frame(title: 'لوحة الأخصائي', children: [
    const Text('أهلاً بكِ في لوحة الأخصائي 👋', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
    const SizedBox(height: 6),
    const Text('متابعة إعادة تأهيل الكاحل — عرض تجريبي', style: TextStyle(color: Colors.black54)),
    const SizedBox(height: 16),
    const _Stat('المرضى المسجلون', '1', icon: Icons.people_outline),
    const _Stat('الالتزام هذا الأسبوع', '85%', icon: Icons.check_circle_outline),
    const _Stat('التنبيهات', '2', icon: Icons.notifications_outlined),
    _Section(title: 'المرضى تحت المتابعة', child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const ListTile(contentPadding: EdgeInsets.zero, leading: CircleAvatar(child: Icon(Icons.person_outline)), title: Text('سارة أحمد — اسم افتراضي'), subtitle: Text('إصابة الكاحل · 35° · الالتزام 85%')),
      const _Go('فتح ملف المريض', SpecialistPatientRecordPage()),
    ])),
    const _Section(title: 'آخر التنبيهات', child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text('⚠️ تم تسجيل حركة تجاوزت الحد التجريبي.'),
      SizedBox(height: 10),
      Text('🔔 تمرين مجدول لم يُسجّل إكماله.'),
    ])),
    const _Go('عرض التقارير', SpecialistReportsPage()),
    const _Go('التنبيهات التجريبية', SpecialistAlertsPage()),
    const _Go('متابعة مراحل التعافي', SpecialistTimelinePage()),
  ]);
}

class SpecialistPatientRecordPage extends StatefulWidget {
  const SpecialistPatientRecordPage({super.key});
  @override
  State<SpecialistPatientRecordPage> createState() => _SpecialistPatientRecordPageState();
}

class _SpecialistPatientRecordPageState extends State<SpecialistPatientRecordPage> {
  final _note = TextEditingController();
  String? _localNote;

  @override
  void dispose() { _note.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => _Frame(title: 'ملف المريض', children: [
    const _Section(title: 'سارة أحمد — ملف افتراضي PT-001', child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text('الحالة: قيد التأهيل · الإصابة: الكاحل'),
      SizedBox(height: 7),
      Text('بداية المتابعة: 1 أكتوبر 2026'),
      Text('آخر متابعة: 12 نوفمبر 2026'),
    ])),
    const _Section(title: 'نبذة عن الحالة والأدوية', child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text('مريضة افتراضية في برنامج إعادة تأهيل الكاحل، مع مراجعة الحركة والالتزام بالتمارين.'),
      SizedBox(height: 10),
      Text('الأدوية: NSAIDs — مثال توضيحي وليس وصفة أو توصية علاجية.'),
    ])),
    const _Section(title: 'الخطة قصيرة المدى (1–3 أسابيع)', child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      ListTile(title: Text('الأسبوع الأول'), subtitle: Text('التقييم الأولي وتسجيل الألم ومدى الحركة.')),
      ListTile(title: Text('الأسبوع الثاني'), subtitle: Text('متابعة التمارين الموصوفة وتوثيق الالتزام.')),
      ListTile(title: Text('الأسبوع الثالث'), subtitle: Text('إعادة القياس ومراجعة الانتقال للخطة الطويلة.')),
    ])),
    const _Section(title: 'الخطة طويلة المدى', child: const TextPlaceholder()),
    const _Stat('زاوية الحركة المسجلة', '35°'),
    const _Stat('الالتزام الأسبوعي', '85%'),
    const _Stat('جلسات مكتملة', '17/20'),
    _Section(title: 'ملاحظات الأخصائي — تجريبية فقط', child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      TextField(controller: _note, maxLines: 4, decoration: const InputDecoration(border: OutlineInputBorder(), hintText: 'اكتبي ملاحظة تجريبية...')),
      const SizedBox(height: 10),
      FilledButton(onPressed: () { setState(() => _localNote = _note.text); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم حفظ الملاحظة مؤقتاً داخل هذه الصفحة فقط'))); }, child: const Text('حفظ الملاحظة مؤقتاً')),
      if (_localNote != null) Text('آخر ملاحظة في هذه الجلسة: $_localNote', style: const TextStyle(color: Colors.black54)),
      const Text('لا يتم الحفظ في Firebase، وستختفي الملاحظة عند إغلاق الصفحة. لا تدخلي معلومات مرضى فعلية.', style: TextStyle(fontSize: 12, color: Colors.black54)),
    ])),
    const _Go('عرض التقارير', SpecialistReportsPage()),
    const _Go('عرض الخط الزمني', SpecialistTimelinePage()),
  ]);
}

class TextPlaceholder extends StatelessWidget {
  const TextPlaceholder({super.key});
  @override
  Widget build(BuildContext context) => const Text('بعد الأسبوع الثالث: مراجعات دورية للحركة والتمارين وتحديث الأهداف حسب تقييم الأخصائي. وقد تستمر المتابعة لأشهر أو سنوات بحسب الحالة.');
}

class SpecialistReportsPage extends StatelessWidget {
  const SpecialistReportsPage({super.key});
  @override
  Widget build(BuildContext context) {
    const adherence = [55,65,75,85];
    const angles = [20,25,30,35];
    const alerts = [4,3,2,2];
    return _Frame(title: 'التقارير', children: [
      const Text('التقارير والإحصائيات 📊', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      const Text('ملخص توضيحي لتقدم الحالة الافتراضية سارة أحمد'),
      const SizedBox(height: 16),
      const _Stat('الالتزام الأسبوعي', '85%'),
      const _Stat('التمارين المكتملة', '17'),
      const _Stat('آخر زاوية مسجلة', '35°'),
      _Section(title: 'الالتزام حسب الأسبوع', child: Column(children: [
        for (var i = 0; i < adherence.length; i++) Padding(padding: const EdgeInsets.only(bottom: 14), child: Row(children: [
          SizedBox(width: 74, child: Text('الأسبوع ${i + 1}')),
          Expanded(child: LinearProgressIndicator(value: adherence[i] / 100, minHeight: 12, borderRadius: BorderRadius.circular(7))),
          SizedBox(width: 50, child: Text('${adherence[i]}%', textAlign: TextAlign.left)),
        ])),
      ])),
      _Section(title: 'ملخص قياسات الحركة', child: Column(children: [
        const Row(children: [Expanded(child: Text('الأسبوع', style: TextStyle(fontWeight: FontWeight.bold))), Expanded(child: Text('زاوية الحركة', style: TextStyle(fontWeight: FontWeight.bold))), Expanded(child: Text('تنبيهات', style: TextStyle(fontWeight: FontWeight.bold)))]),
        const Divider(),
        for (var i = 0; i < angles.length; i++) Padding(padding: const EdgeInsets.symmetric(vertical: 9), child: Row(children: [
          Expanded(child: Text('${i+1}')),
          Expanded(child: Text('${angles[i]}°')),
          Expanded(child: Text('${alerts[i]}')),
        ])),
      ])),
      const Text('جميع الأرقام توضيحية، وليست دليلاً على التحسن الطبي.', style: TextStyle(color: Colors.black54, fontSize: 12)),
    ]);
  }
}

class SpecialistTimelinePage extends StatelessWidget {
  const SpecialistTimelinePage({super.key});
  @override
  Widget build(BuildContext context) => _Frame(title: 'الخط الزمني', children: [
    const Text('الخطة طويلة المدى 🌿', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
    const SizedBox(height: 8),
    const Text('أحداث توضيحية، تبدأ المتابعة طويلة المدى بعد الأسبوع الثالث حسب التقييم.'),
    const SizedBox(height: 16),
    _Section(title: 'مراحل المتابعة', child: Column(children: const [
      ListTile(leading: Icon(Icons.check_circle_outline, color: Colors.green), title: Text('1 أكتوبر 2026 — بداية المتابعة'), subtitle: Text('فتح الملف وتسجيل البيانات الأساسية.')),
      ListTile(leading: Icon(Icons.check_circle_outline, color: Colors.green), title: Text('8 أكتوبر 2026 — القياس الأول'), subtitle: Text('تسجيل زاوية تجريبية 20°.')),
      ListTile(leading: Icon(Icons.check_circle_outline, color: Colors.green), title: Text('22 أكتوبر 2026 — مراجعة الالتزام'), subtitle: Text('مراجعة التمارين المسجلة.')),
      ListTile(leading: Icon(Icons.check_circle_outline, color: Colors.green), title: Text('12 نوفمبر 2026 — متابعة'), subtitle: Text('زاوية تجريبية 35° والتزام 85%.')),
      ListTile(leading: Icon(Icons.event_note, color: Colors.orange), title: Text('19 نوفمبر 2026 — إعادة تقييم'), subtitle: Text('موعد افتراضي مجدول.')),
    ])),
    const _Section(title: 'المراحل القادمة', child: const ColumnPlaceholder()),
    const _Go('العودة إلى ملف المريض', SpecialistPatientRecordPage()),
  ]);
}

class ColumnPlaceholder extends StatelessWidget {
  const ColumnPlaceholder({super.key});
  @override
  Widget build(BuildContext context) => const Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    ListTile(title: Text('متابعة دورية بعد الأسبوع الثالث'), subtitle: Text('مراجعة الحركة والالتزام وتعديل الخطة عند الحاجة.')),
    ListTile(title: Text('خلال الأشهر التالية'), subtitle: Text('تقييم التقدم الوظيفي وتحديث البرنامج.')),
    ListTile(title: Text('متابعة ممتدة عند الحاجة'), subtitle: Text('لا يوجد موعد ثابت للتعافي؛ يختلف حسب الحالة.')),
  ]);
}


class SpecialistAlertsPage extends StatelessWidget {
  const SpecialistAlertsPage({super.key});
  @override
  Widget build(BuildContext context) => _Frame(title: 'تنبيهات الأخصائي', children: [
    const Text('تنبيهات المتابعة', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 23)),
    const SizedBox(height: 12),
    const _Section(title: 'مراجعة مطلوبة', child: ListTile(
      leading: Icon(Icons.warning_amber_rounded, color: Colors.deepOrange),
      title: Text('تجاوز حد حركة افتراضي'),
      subtitle: Text('مثال توضيحي فقط — لا توجد حساسات متصلة أو إشعارات حقيقية.'),
    )),
    const _Section(title: 'تذكير', child: ListTile(
      leading: Icon(Icons.schedule_outlined, color: _blue),
      title: Text('تمرين غير مسجل'),
      subtitle: Text('حدث تجريبي لا يعتمد على بيانات المرضى.'),
    )),
    const _Go('العودة إلى لوحة الأخصائي', SpecialistDashboardPage()),
  ]);
}
