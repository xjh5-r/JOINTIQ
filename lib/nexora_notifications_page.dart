import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'rehab_store.dart';
import 'rehab_theme.dart';

class NexoraNotificationsPage extends StatelessWidget {
  const NexoraNotificationsPage({super.key});
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:const Text('الإشعارات والمتابعة')),body:Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:720),child:ListView(padding:const EdgeInsets.all(18),children:[
    const DemoNote(message:'هذه شاشة متابعة داخل التطبيق وليست إشعارات دفع حقيقية. اكتشاف الضغط أو الحرارة أو تجاوز الحركة يحتاج أجهزة متصلة واختبارات موثوقة.'),
    const SizedBox(height:18),
    const Text('حالة المواعيد',style:TextStyle(fontSize:22,fontWeight:FontWeight.w800)),
    const SizedBox(height:10),
    StreamBuilder<QuerySnapshot<Map<String,dynamic>>>(stream:RehabStore.patientAppointments(),builder:(context,snapshot){
      if(snapshot.hasError)return const RehabCard(child:Text('تعذر قراءة حالة المواعيد'));
      if(!snapshot.hasData)return const Center(child:CircularProgressIndicator());
      if(snapshot.data!.docs.isEmpty)return const RehabCard(child:Text('لا توجد مواعيد مسجلة'));
      return Column(children:[for(final doc in snapshot.data!.docs) Padding(padding:const EdgeInsets.only(bottom:10),child:RehabCard(child:ListTile(
        leading:Icon(doc.data()['status']=='approved'?Icons.check_circle_outline:Icons.notifications_active_outlined,color:RehabTheme.teal),
        title:Text(doc.data()['status']=='approved'?'تم قبول موعدك':doc.data()['status']=='declined'?'تم رفض طلب الموعد':'طلب الموعد قيد المراجعة'),
        subtitle:Text('${(doc.data()['startsAt'] as Timestamp).toDate().toLocal()}'),
      )))]);
    }),
    const SizedBox(height:20),
    const RehabCard(child:ListTile(leading:Icon(Icons.sensors_off,color:Colors.orange),title:Text('الجبيرة غير متصلة'),subtitle:Text('لن تُنشأ تنبيهات حساسات حقيقية إلى أن يتم ربط الجهاز.'))),
  ]))));
}
