import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'nexora_plan.dart';
import 'rehab_store.dart';
import 'rehab_theme.dart';

/// Explicitly a local UI simulator. No hardware, BLE, or measurement history.
class NexoraLiveTrackingPage extends StatefulWidget {
  const NexoraLiveTrackingPage({super.key});
  @override State<NexoraLiveTrackingPage> createState() => _NexoraLiveTrackingPageState();
}
class _NexoraLiveTrackingPageState extends State<NexoraLiveTrackingPage> {
  double simulated = 30;
  @override Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('Live Tracking | تتبع الحركة')), body: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 760), child: StreamBuilder<DocumentSnapshot<Map<String,dynamic>>>(
    stream: NexoraPlan.watch(RehabStore.uid), builder: (context, snap) {
      if (snap.hasError) return const Center(child: Text('تعذر قراءة خطة الحركة'));
      if (!snap.hasData) return const Center(child: CircularProgressIndicator());
      final plan = snap.data!.exists ? NexoraPlan.fromMap(snap.data!.data()!) : null;
      final outside = plan != null && (simulated < plan.romMin || simulated > plan.romMax);
      return ListView(padding: const EdgeInsets.all(18), children: [
        const DemoNote(message: 'محاكي تفاعلي فقط، بدون Bluetooth أو حساس فعلي. قيمة الزاوية تتحكمين بها يدوياً ولا تُحفظ كسجل علاجي.'),
        const SizedBox(height: 16),
        RehabCard(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const Text('زاوية حركة تجريبية', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          Text('${simulated.round()}°', textAlign: TextAlign.center, style: const TextStyle(fontSize: 54, color: RehabTheme.teal, fontWeight: FontWeight.w800)),
          const Text('هذه ليست قراءة من الجبيرة', textAlign: TextAlign.center, style: TextStyle(color: Colors.black54)),
          Slider(value: simulated, min: 0, max: 180, divisions: 180, label: '${simulated.round()}°', onChanged: (v) => setState(() => simulated = v)),
          const SizedBox(height: 8),
          if (plan == null) const Text('لم تُسجل حدود ROM بعد. يلزم إعداد الخطة من الأخصائي.'),
          if (plan != null) Text('حدود الخطة الرقمية: ${plan.romMin.toStringAsFixed(0)}° إلى ${plan.romMax.toStringAsFixed(0)}°'),
          if (plan != null) Container(margin: const EdgeInsets.only(top: 12), padding: const EdgeInsets.all(13), decoration: BoxDecoration(color: outside ? const Color(0xFFFFE7E5) : RehabTheme.pale, borderRadius: BorderRadius.circular(13)), child: Text(
            outside ? 'في المحاكاة: الزاوية خارج النطاق المسجل' : 'في المحاكاة: الزاوية ضمن النطاق المسجل',
            style: TextStyle(fontWeight: FontWeight.bold, color: outside ? const Color(0xFF922F2B) : RehabTheme.teal),
          )),
        ])),
        const SizedBox(height: 14),
        const RehabCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('المستشعرات المتصلة: 0', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          SizedBox(height: 8),
          Text('السرعة • التكرارات التلقائية • ROM الحي • الضغط: غير متاح قبل توصيل ESP32 وIMU والإنكودر.'),
        ])),
      ]);
    },
  ))));
}
