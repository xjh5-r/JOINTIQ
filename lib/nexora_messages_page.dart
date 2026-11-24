import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'rehab_store.dart';
import 'rehab_theme.dart';

class NexoraMessagesPage extends StatefulWidget {
  const NexoraMessagesPage({super.key, required this.patientId, required this.title});
  final String patientId;
  final String title;
  @override State<NexoraMessagesPage> createState()=>_NexoraMessagesPageState();
}
class _NexoraMessagesPageState extends State<NexoraMessagesPage> {
  final controller=TextEditingController();
  bool busy=false;
  CollectionReference<Map<String, dynamic>> get collection => RehabStore.db.collection('users').doc(widget.patientId).collection('messages');
  @override void dispose(){controller.dispose();super.dispose();}
  Future<void> send() async {
    final message=controller.text.trim();
    if(message.isEmpty||busy) return;
    if(message.length>1000) {ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('الرسالة أطول من 1000 حرف')));return;}
    setState(()=>busy=true);
    try {
      await collection.add({'senderId':FirebaseAuth.instance.currentUser!.uid,'text':message,'createdAt':FieldValue.serverTimestamp()});
      controller.clear();
    } catch (_) {if(mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('تعذر إرسال الرسالة، تحققي من الصلاحيات والإنترنت.')));}
    finally {if(mounted) setState(()=>busy=false);}
  }
  @override Widget build(BuildContext context)=>Scaffold(appBar:AppBar(title:Text(widget.title)), body:Center(child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:750),child:Column(children:[
    const Padding(padding:EdgeInsets.all(14),child:DemoNote(message:'مراسلات نصية محفوظة بين المريض والأخصائي المعيّن له. ليست قناة طوارئ، ولا يُرسل عبرها معلومات حقيقية قبل الموافقات والاختبار الأمني.')),
    Expanded(child:StreamBuilder<QuerySnapshot<Map<String,dynamic>>>(stream:collection.orderBy('createdAt',descending:true).limit(60).snapshots(),builder:(context,snapshot){
      if(snapshot.hasError) return const Center(child:Text('تعذر عرض الرسائل. تحققي من Firestore Rules.'));
      if(!snapshot.hasData) return const Center(child:CircularProgressIndicator());
      if(snapshot.data!.docs.isEmpty) return const Center(child:Text('لا توجد رسائل بعد'));
      return ListView(reverse:true,padding:const EdgeInsets.symmetric(horizontal:16,vertical:10),children:[for(final doc in snapshot.data!.docs) Align(
        alignment:doc.data()['senderId']==FirebaseAuth.instance.currentUser?.uid?Alignment.centerRight:Alignment.centerLeft,
        child:Container(constraints:const BoxConstraints(maxWidth:500),margin:const EdgeInsets.only(bottom:10),padding:const EdgeInsets.all(13),decoration:BoxDecoration(color:doc.data()['senderId']==FirebaseAuth.instance.currentUser?.uid?RehabTheme.pale:Colors.white,borderRadius:BorderRadius.circular(16)),child:Text(doc.data()['text'] as String? ?? '')),
      )]);
    })),
    SafeArea(top:false,child:Padding(padding:const EdgeInsets.all(12),child:Row(children:[Expanded(child:TextField(controller:controller,maxLines:2,maxLength:1000,decoration:const InputDecoration(hintText:'اكتبي رسالة...'))),const SizedBox(width:9),IconButton.filled(onPressed:busy?null:send,tooltip:'إرسال',icon:const Icon(Icons.send))]))),
  ]))));
}
