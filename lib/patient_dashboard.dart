
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'exercises_page.dart';
import 'compliance_page.dart';
import 'online_sessions_page.dart';
import 'rehab_theme.dart';
import 'rehab_store.dart';
import 'patient_plan_page.dart';
import 'nexora_device_page.dart';
import 'nexora_notifications_page.dart';
import 'nexora_messages_page.dart';
import 'nexora_live_tracking_page.dart';
import 'nexora_reports_page.dart';
import 'nexora_patients_page.dart';

class PatientDashboard extends StatelessWidget {
  const PatientDashboard({super.key});

  void _open(BuildContext context, Widget page) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => page),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'NEXORA | المريض',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            tooltip: 'تسجيل الخروج',
            icon: const Icon(Icons.logout_outlined),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
            },
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 850),
          child: ListView(
            padding: const EdgeInsets.all(18),
            children: [
              // اسم المريض والأخصائي المسؤول
              const _PatientWelcomeCard(),

              const SizedBox(height: 20),

              const DemoNote(
                message:
                    'نموذج أولي للعرض؛ لا تستخدم الجبيرة للتثبيت الطبي قبل اختبار آليتها الميكانيكية واعتماد المختص.',
              ),

              const SizedBox(height: 20),

              // ملخص حالة المريض
              LayoutBuilder(
                builder: (context, constraints) {
                  final width = constraints.maxWidth > 550
                      ? (constraints.maxWidth - 24) / 3
                      : (constraints.maxWidth - 12) / 2;

                  return Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      _Metric(
                        '--',
                        'زاوية ROM الحية (غير متصلة)',
                        Icons.show_chart,
                        width,
                      ),
                      _Metric(
                        'غير متصل',
                        'مستشعرات الجبيرة',
                        Icons.bluetooth_disabled,
                        width,
                      ),
                      StreamBuilder<
                          DocumentSnapshot<Map<String, dynamic>>>(
                        stream: RehabStore.todayStream(),
                        builder: (context, snap) {
                          final completed =
                              (snap.data?.data()?['completed']
                                      as List<dynamic>?) ??
                                  [];

                          final done = completed.length.clamp(0, 3);
                          final percentage =
                              (done / 3 * 100).round();

                          return _Metric(
                            '$percentage%',
                            'إنجاز التمارين',
                            Icons.task_alt,
                            width,
                          );
                        },
                      ),
                    ],
                  );
                },
              ),

              const SizedBox(height: 25),

              const Text(
                'خدماتك',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),

              const SizedBox(height: 12),

              _Service(
                Icons.calendar_view_week_outlined,
                'My Plan | الجدول الأسبوعي',
                'عرض أيام العلاج وحدود الحركة وهدف الجلسات',
                () => _open(
                  context,
                  const PatientPlanPage(),
                ),
              ),

              _Service(
                Icons.fitness_center_outlined,
                'Exercises | تمارين اليوم',
                'التمارين الموصوفة وتسجيل الإنجاز',
                () => _open(
                  context,
                  const ExercisesPage(),
                ),
              ),

              _Service(
                Icons.timeline_outlined,
                'My Progress | تقدمي',
                'تقارير التمارين والتقييمات المسجلة في Firebase',
                () => _open(
                  context,
                  NexoraReportsPage(
                    patientId: RehabStore.uid,
                    patientName: 'تقدمي',
                    patientView: true,
                  ),
                ),
              ),

              _Service(
                Icons.donut_large_outlined,
                'متابعة الالتزام',
                'إنجاز محفوظ في Firebase عند تسجيل التمارين',
                () => _open(
                  context,
                  const CompliancePage(),
                ),
              ),

              _Service(
                Icons.video_call_outlined,
                'Appointments | المواعيد',
                'طلب موعد ومتابعة الجلسات المنجزة والمتبقية',
                () => _open(
                  context,
                  const OnlineSessionsPage(),
                ),
              ),

              _Service(
                Icons.show_chart,
                'Live Tracking | تتبع الحركة',
                'محاكي زوايا للمناقشة والعرض وليس حساساً حقيقياً',
                () => _open(
                  context,
                  const NexoraLiveTrackingPage(),
                ),
              ),

              _Service(
                Icons.sensors_outlined,
                'My Device | جبيرتي الذكية',
                'حالة الاتصال والضغط والحرارة ومحاكاة ROM',
                () => _open(
                  context,
                  const NexoraDevicePage(),
                ),
              ),

              _Service(
                Icons.person_add_alt_1_outlined,
                'ربط الأخصائي',
                'إرسال طلب ربط آمن باستخدام UID',
                () => _open(
                  context,
                  const NexoraPatientLinkPage(),
                ),
              ),

              _Service(
                Icons.notifications_none_outlined,
                'الإشعارات',
                'متابعة حالة مواعيدك والتنبيهات',
                () => _open(
                  context,
                  const NexoraNotificationsPage(),
                ),
              ),

              _Service(
                Icons.chat_outlined,
                'Messages | رسائل الأخصائي',
                'التواصل النصي مع الأخصائي المعيّن',
                () => _open(
                  context,
                  NexoraMessagesPage(
                    patientId: RehabStore.uid,
                    title: 'رسائلي مع الأخصائي',
                  ),
                ),
              ),

              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

// بطاقة الترحيب وبيانات الأخصائي
class _PatientWelcomeCard extends StatelessWidget {
  const _PatientWelcomeCard();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<
        DocumentSnapshot<Map<String, dynamic>>>(
      stream: RehabStore.db
          .collection('users')
          .doc(RehabStore.uid)
          .snapshots(),
      builder: (context, patientSnap) {
        if (patientSnap.hasError) {
          return _welcomeCard(
            patientName: 'المريض',
            specialistInfo: 'تعذر تحميل بيانات الحساب',
          );
        }

        if (!patientSnap.hasData) {
          return _welcomeCard(
            patientName: 'جارٍ التحميل...',
            specialistInfo: 'جارٍ تحميل معلومات الأخصائي...',
          );
        }

        final patient = patientSnap.data?.data();

        final patientName =
            (patient?['displayName'] as String?)?.trim();

        final specialistId =
            (patient?['assignedSpecialistId'] as String?)
                    ?.trim() ??
                '';

        final name = patientName == null ||
                patientName.isEmpty
            ? 'المريض'
            : patientName;

        if (specialistId.isEmpty) {
          return _welcomeCard(
            patientName: name,
            specialistInfo: 'لم يتم تعيين أخصائي بعد',
          );
        }

        return StreamBuilder<
            DocumentSnapshot<Map<String, dynamic>>>(
          stream: RehabStore.db
              .collection('users')
              .doc(specialistId)
              .snapshots(),
          builder: (context, specialistSnap) {
            if (specialistSnap.hasError) {
              return _welcomeCard(
                patientName: name,
                specialistInfo:
                    'تعذر قراءة معلومات الأخصائي',
              );
            }

            if (!specialistSnap.hasData) {
              return _welcomeCard(
                patientName: name,
                specialistInfo:
                    'جارٍ تحميل معلومات الأخصائي...',
              );
            }

            final specialist =
                specialistSnap.data?.data();

            if (specialist == null ||
                specialist['role'] != 'specialist') {
              return _welcomeCard(
                patientName: name,
                specialistInfo:
                    'معلومات الأخصائي غير متاحة',
              );
            }

            final specialistName =
                (specialist['displayName'] as String?)
                    ?.trim();

            final specialty =
                (specialist['specialty'] as String?)
                    ?.trim();

            final shownName = specialistName == null ||
                    specialistName.isEmpty
                ? 'أخصائي غير مسمى'
                : specialistName;

            final specialistInfo = specialty == null ||
                    specialty.isEmpty
                ? shownName
                : '$shownName — $specialty';

            return _welcomeCard(
              patientName: name,
              specialistInfo: specialistInfo,
            );
          },
        );
      },
    );
  }

  Widget _welcomeCard({
    required String patientName,
    required String specialistInfo,
  }) {
    return Container(
      padding: const EdgeInsets.all(23),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF167E91),
            Color(0xFF21566D),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'مرحباً بك 👋',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            patientName,
            style: const TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'خطوتك نحو تعافٍ آمن',
            style: TextStyle(
              color: Colors.white,
              fontSize: 17,
            ),
          ),
          const SizedBox(height: 15),
          const Divider(color: Colors.white30),
          const SizedBox(height: 8),
          const Text(
            'الأخصائي المسؤول عن حالتك',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            specialistInfo,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.symmetric(
              vertical: 8,
              horizontal: 12,
            ),
            decoration: BoxDecoration(
              color: Colors.white.withValues(
                alpha: 0.15,
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Text(
              'الجبيرة غير متصلة • لا توجد قياسات حقيقية',
              style: TextStyle(
                color: Colors.white,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// بطاقة الإحصائيات
class _Metric extends StatelessWidget {
  const _Metric(
    this.value,
    this.label,
    this.icon,
    this.width,
  );

  final String value;
  final String label;
  final IconData icon;
  final double width;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: RehabCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              icon,
              color: RehabTheme.teal,
              size: 24,
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: const TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.black54,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// بطاقة الخدمات
class _Service extends StatelessWidget {
  const _Service(
    this.icon,
    this.title,
    this.subtitle,
    this.onTap,
  );

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 11),
      child: RehabCard(
        child: ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: RehabTheme.pale,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(
              icon,
              color: RehabTheme.teal,
            ),
          ),
          title: Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
            ),
          ),
          subtitle: Text(
            subtitle,
            style: const TextStyle(fontSize: 12),
          ),
          trailing: const Icon(
            Icons.chevron_left,
          ),
          onTap: onTap,
        ),
      ),
    );
  }
}
