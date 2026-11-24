import 'package:flutter/material.dart';

class RehabTheme {
  static const ink = Color(0xFF142F42);
  static const teal = Color(0xFF157E91);
  static const pale = Color(0xFFE5F5F4);
  static const bg = Color(0xFFF5F8FA);
  static const orange = Color(0xFFE59D52);

  static ThemeData build() {
    final base = ThemeData(useMaterial3: true, colorScheme: ColorScheme.fromSeed(seedColor: teal));
    return base.copyWith(
      scaffoldBackgroundColor: bg,
      appBarTheme: const AppBarTheme(backgroundColor: bg, foregroundColor: ink, centerTitle: false, elevation: 0),
      cardTheme: CardThemeData(color: Colors.white, elevation: 0, margin: EdgeInsets.zero, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: const BorderSide(color: Color(0xFFE6EFF2)))),
      filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(backgroundColor: teal, foregroundColor: Colors.white, minimumSize: const Size(0, 48), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)))),
      inputDecorationTheme: InputDecorationTheme(filled: true, fillColor: Colors.white, border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)), contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15)),
      textTheme: base.textTheme.apply(bodyColor: ink, displayColor: ink),
    );
  }
}

class RehabCard extends StatelessWidget {
  const RehabCard({super.key, required this.child, this.padding = const EdgeInsets.all(18)});
  final Widget child;
  final EdgeInsets padding;
  @override
  Widget build(BuildContext context) => Card(child: Padding(padding: padding, child: child));
}

class DemoNote extends StatelessWidget {
  const DemoNote({super.key, this.message = 'نسخة عرض تجريبية: لا توجد قياسات حية أو حجوزات مؤكدة بعد.'});
  final String message;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(13),
    decoration: BoxDecoration(color: const Color(0xFFFFF4E8), borderRadius: BorderRadius.circular(13)),
    child: Row(children: [const Icon(Icons.info_outline, color: Color(0xFFAD6A31), size: 19), const SizedBox(width: 9), Expanded(child: Text(message, style: const TextStyle(fontSize: 12, color: Color(0xFF85562B))))]),
  );
}
