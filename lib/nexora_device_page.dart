import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'nexora_plan.dart';
import 'rehab_store.dart';
import 'rehab_theme.dart';

class NexoraDevicePage extends StatefulWidget {
  const NexoraDevicePage({super.key});
  @override
  State<NexoraDevicePage> createState() => _NexoraDevicePageState();
}
class _NexoraDevicePageState extends State<NexoraDevicePage> {
  double simulatedAngle = 30;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('جبيرة Nexora الذكية')),
    body: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 760), child: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: NexoraPlan.watch(RehabStore.uid),
      builder: (context, snapshot) {
        if(snapshot.hasError) return const Center(child: Text('تعذر قراءة خطة الجبيرة.'));
        if(!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final plan = snapshot.data!.exists ? NexoraPlan.fromMap(snapshot.data!.data()!) : null;
        final overLimit = plan != null && (simulatedAngle < plan.romMin || simulatedAngle > plan.romMax);
        return ListView(padding: const EdgeInsets.all(18), children: [
          const DemoNote(message: 'لا يوجد اتصال بالجبيرة أو قياسات حقيقية. المحاكي أدناه لتوضيح شكل التنبيهات فقط، ولا يثبت أو يحرك المفصل.'),
          const SizedBox(height: 15),
          RehabCard(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            const Text('حالة الجبيرة', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w800)),
            const SizedBox(height: 15),
            const _Line(Icons.bluetooth_disabled, 'الاتصال', 'غير متصل'),
            const _Line(Icons.battery_unknown_outlined, 'البطارية', 'غير معروفة'),
            _Line(Icons.settings_suggest_outlined, 'الوضع المسجل', plan == null ? 'لم تُحدد خطة بعد' : NexoraPlan.modes[plan.mode] ?? plan.mode),
            _Line(Icons.accessibility_new, 'المفصل', plan == null ? 'غير محدد' : NexoraPlan.joints[plan.joint] ?? plan.joint),
            const Divider(height: 28),
            const Text('الحساسات المخطط لها', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 9),
            const Text('IMU ×2  ·  FSR ×3  ·  Angle Encoder ×1  ·  Temperature ×1', style: TextStyle(color: Colors.black54)),
            const SizedBox(height: 7),
            const Text('جميعها: لم تُوصل بعد', style: TextStyle(color: Colors.orange)),
          ])),
          const SizedBox(height: 15),
          RehabCard(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            const Text('محاكاة قراءة زاوية الحركة', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            Text('قراءة افتراضية: ${simulatedAngle.round()}°', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: RehabTheme.teal)),
            Slider(value: simulatedAngle, min: 0, max: 180, divisions: 180, label: '${simulatedAngle.round()}°', onChanged: (v) => setState(()=> simulatedAngle=v)),
            if (plan == null) const DemoNote(message: 'لم يحدد الأخصائي نطاق حركة بعد؛ لا يمكن تقييم تجاوز الزاوية.'),
            if (plan != null) Text('النطاق المسجل: ${plan.romMin.toStringAsFixed(0)}° – ${plan.romMax.toStringAsFixed(0)}°'),
            if (plan != null) Padding(padding: const EdgeInsets.only(top: 8), child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: overLimit ? const Color(0xFFFFE9E7) : RehabTheme.pale, borderRadius: BorderRadius.circular(12)),
              child: Text(overLimit ? '⚠️ في هذه المحاكاة فقط: الزاوية خارج النطاق المسجل' : 'في هذه المحاكاة فقط: الزاوية داخل النطاق المسجل', style: TextStyle(color: overLimit ? const Color(0xFF9C322B) : RehabTheme.teal, fontWeight: FontWeight.bold)),
            )),
          ])),
          const SizedBox(height: 15),
          const RehabCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('سلامة التثبيت', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
            SizedBox(height: 8),
            Text('يجب أن تكون حدود الحركة والتثبيت معتمدة على مفصلة ميكانيكية قابلة للضبط، وليس على البرنامج أو البطارية وحدهما.'),
            SizedBox(height: 8),
            Text('قراءات الضغط والحرارة ووقت الارتداء والتنبيهات بالاهتزاز غير متاحة قبل تصنيع النموذج واختباره.', style: TextStyle(color: Colors.black54)),
          ])),
        ]);
      },
    ))),
  );
}
class _Line extends StatelessWidget {
  const _Line(this.icon,this.label,this.value);
  final IconData icon;
  final String label, value;
  @override Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(bottom: 12), child: Row(children: [Icon(icon,color:RehabTheme.teal), const SizedBox(width:9), Expanded(child:Text(label)), Text(value,style:const TextStyle(fontWeight:FontWeight.bold))]));
}
