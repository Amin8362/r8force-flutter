// نقطهٔ ورود اپ ریاضی‌پلاس / R8Force.
//
// اجرا:
//   flutter pub get
//   flutter run                 (موبایل/وب در دسترس)
//   flutter run -d linux        (دسکتاپ لینوکس)
//   flutter run -d windows      (دسکتاپ ویندوز)
//
// این فایل فقط MaterialApp را با جهت راست‌به‌چپ (فارسی) می‌سازد و AppShell
// (گالری/پوستهٔ ۱۰ صفحه) را به‌عنوان صفحهٔ خانه نشان می‌دهد.

import 'package:flutter/material.dart';

import 'app_shell.dart';
import 'core/theme.dart';

void main() {
  runApp(const R8ForceApp());
}

class R8ForceApp extends StatelessWidget {
  const R8ForceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ریاضی‌پلاس / R8Force',
      debugShowCheckedModeBanner: false,
      theme: buildThemeData(mobileLight),
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox(),
        );
      },
      home: const AppShell(),
    );
  }
}
