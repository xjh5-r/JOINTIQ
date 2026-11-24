import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_options.dart';
import 'patient_dashboard.dart';
import 'specialist_portal.dart';
import 'rehab_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const SmartRehabApp());
}
class SmartRehabApp extends StatelessWidget {
  const SmartRehabApp({super.key});
  @override Widget build(BuildContext context) => MaterialApp(
    title: 'Nexora | جبيرتك الذكية', debugShowCheckedModeBanner: false,
    theme: RehabTheme.build(),
    builder: (context, child) => Directionality(textDirection: TextDirection.rtl, child: child!),
    home: const AuthGate(),
  );
}
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});
  @override Widget build(BuildContext context) => StreamBuilder<User?>(
    stream: FirebaseAuth.instance.authStateChanges(),
    builder: (context, auth) {
      if (auth.connectionState == ConnectionState.waiting) return const _Loading();
      if (auth.hasError) return const Scaffold(body: Center(child: Text('تعذر التحقق من الجلسة')));
      final user = auth.data;
      debugPrint('CURRENT AUTH UID: ${user?.uid}');
      if (user == null) return const LoginPage();
      return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
       stream: FirebaseFirestore.instance
    .collection('users')
    .doc(user.uid)
    .snapshots(includeMetadataChanges: true),
    
        builder: (context, profile) {
          if (profile.connectionState == ConnectionState.waiting) return const _Loading();
          if (profile.hasError) return Scaffold(body: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text('تعذر قراءة صلاحيات الحساب. تأكدي من إعداد قواعد Firestore.'),
            TextButton(onPressed: () => FirebaseAuth.instance.signOut(), child: const Text('تسجيل الخروج')),
          ])));
          final role = profile.data?.data()?['role'];
          debugPrint('FIREBASE PROJECT: ${FirebaseFirestore.instance.app.options.projectId}');
debugPrint('PROFILE EXISTS: ${profile.data?.exists}');
debugPrint('FROM CACHE: ${profile.data?.metadata.isFromCache}');
debugPrint('PROFILE DATA: ${profile.data?.data()}');
debugPrint('ROLE: $role');
          if (role == 'patient') return const PatientDashboard();
          if (role == 'specialist') return const SpecialistPortal();
          return Scaffold(body: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 420), child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.admin_panel_settings_outlined, size: 46, color: RehabTheme.teal),
            const SizedBox(height: 14),
            const Text('الحساب يحتاج تفعيل الدور', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text('أنشئي ملف users/UID بدور patient أو specialist من Firebase Console. لا يمكن للمستخدم منح نفسه صلاحية الأخصائي.', textAlign: TextAlign.center),
            const SizedBox(height: 16),
            SelectableText('UID: ${user.uid}'),
            TextButton(onPressed: () => FirebaseAuth.instance.signOut(), child: const Text('تسجيل الخروج')),
          ]))));
        },
      );
    },
  );
}
class _Loading extends StatelessWidget {
  const _Loading();
  @override Widget build(BuildContext context) => const Scaffold(body: Center(child: CircularProgressIndicator()));
}
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override State<LoginPage> createState() => _LoginPageState();
}
class _LoginPageState extends State<LoginPage> {
  final email = TextEditingController();
  final password = TextEditingController();
  bool busy = false;
  bool hide = true;
  @override void dispose() { email.dispose(); password.dispose(); super.dispose(); }
  Future<void> login() async {
    if (busy) return;
    if (email.text.trim().isEmpty || password.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('أدخلي البريد وكلمة المرور')));
      return;
    }
    setState(() => busy = true);
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(email: email.text.trim(), password: password.text);
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      final msg = switch (e.code) {
        'invalid-email' => 'البريد الإلكتروني غير صحيح',
        'invalid-credential' || 'wrong-password' || 'user-not-found' => 'بيانات الدخول غير صحيحة',
        'too-many-requests' => 'محاولات كثيرة، حاولي لاحقاً',
        'network-request-failed' => 'تأكدي من اتصال الإنترنت',
        _ => 'تعذر تسجيل الدخول (${e.code})',
      };
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تعذر الاتصال بخدمة الدخول')));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }
  @override Widget build(BuildContext context) => Scaffold(body: Center(child: SingleChildScrollView(padding: const EdgeInsets.all(20), child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 440), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    const SizedBox(height: 25),
    const Center(child: CircleAvatar(radius: 44, backgroundColor: RehabTheme.pale, child: Icon(Icons.monitor_heart_outlined, size: 45, color: RehabTheme.teal))),
    const SizedBox(height: 20),
    const Text('NEXORA', textAlign: TextAlign.center, style: TextStyle(fontSize: 32, fontWeight: FontWeight.w800, letterSpacing: 2)),
    const Text('الجبيرة الذكية المتكيفة للتأهيل', textAlign: TextAlign.center, style: TextStyle(color: RehabTheme.teal)),
    const SizedBox(height: 32),
    const Text('أهلاً بعودتك', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
    const SizedBox(height: 12),
    TextField(controller: email, keyboardType: TextInputType.emailAddress, autofillHints: const [AutofillHints.email], decoration: const InputDecoration(labelText: 'البريد الإلكتروني', prefixIcon: Icon(Icons.email_outlined))),
    const SizedBox(height: 12),
    TextField(controller: password, obscureText: hide, onSubmitted: (_) => login(), decoration: InputDecoration(labelText: 'كلمة المرور', prefixIcon: const Icon(Icons.lock_outlined), suffixIcon: IconButton(icon: Icon(hide ? Icons.visibility_outlined : Icons.visibility_off_outlined), onPressed: () => setState(() => hide = !hide)))),
    const SizedBox(height: 20),
    FilledButton(onPressed: busy ? null : login, child: busy ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text('تسجيل الدخول')),
    const SizedBox(height: 12),
    OutlinedButton.icon(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PatientRegistrationPage())), icon: const Icon(Icons.person_add_outlined), label: const Text('إنشاء حساب مريض جديد')),
    const SizedBox(height: 20),
    const DemoNote(message: 'دخول المريض والأخصائي من نفس الصفحة. يتم تحديد الصلاحية من ملف الحساب في Firebase، وليس من اختيار يدوي.'),
  ])))));
}


/// Public sign-up provisions a *patient* profile only; it never grants clinician permissions.
class PatientRegistrationPage extends StatefulWidget {
  const PatientRegistrationPage({super.key});
  @override State<PatientRegistrationPage> createState() => _PatientRegistrationPageState();
}
class _PatientRegistrationPageState extends State<PatientRegistrationPage> {
  final name = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();
  bool saving = false;
  @override void dispose() { name.dispose(); email.dispose(); password.dispose(); super.dispose(); }
  Future<void> register() async {
    final displayName = name.text.trim();
    if (displayName.isEmpty || displayName.length > 80 ||
        !email.text.trim().contains('@') || password.text.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('أدخلي اسماً صحيحاً وبريداً وكلمة مرور 6 رموز على الأقل'))); return;
    }
    setState(() => saving = true);
    try {
      final result = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email.text.trim(), password: password.text,
      );
      await FirebaseFirestore.instance.collection('users').doc(result.user!.uid).set({
        'role': 'patient',
        'displayName': displayName,
        'assignedSpecialistId': '',
        'createdAt': FieldValue.serverTimestamp(),
      });
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم إنشاء حساب المريض. الآن أرسلي طلب ربط للأخصائي.')));
    } on FirebaseAuthException catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تعذر إنشاء الحساب: ${e.code}')));
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('أُنشئ حساب الدخول لكن تعذر إنشاء ملف Firestore. راجعي Rules قبل المتابعة.')));
    } finally { if (mounted) setState(() => saving = false); }
  }
  @override Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('إنشاء حساب مريض')), body: Center(child: SingleChildScrollView(padding: const EdgeInsets.all(18), child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 500), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    const DemoNote(message: 'التسجيل هنا للمرضى فقط. حساب الأخصائي يتم إنشاؤه وتفعيل دوره من مدير Firebase، حفاظاً على خصوصية المرضى.'),
    const SizedBox(height: 17),
    TextField(controller: name, maxLength: 80, decoration: const InputDecoration(labelText: 'الاسم التجريبي')),
    const SizedBox(height: 8),
    TextField(controller: email, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(labelText: 'البريد الإلكتروني')),
    const SizedBox(height: 8),
    TextField(controller: password, obscureText: true, decoration: const InputDecoration(labelText: 'كلمة المرور (6 رموز على الأقل)')),
    const SizedBox(height: 15),
    FilledButton(onPressed: saving ? null : register, child: Text(saving ? 'جارٍ التسجيل...' : 'إنشاء حساب مريض')),
  ])))));
}
