import 'package:flutter/material.dart';

/// پالت‌های رنگی اپ — معادل app/core/theme.py در نسخهٔ پایتون.
/// سه پالت اصلی: روشن (داشبورد/دبیرستان خنثی)، دبستانی شاد و پررنگ،
/// دبیرستانی/کنکوری جدی و تیره، و پالت R8Force برای صفحات دسکتاپ.
class Palette {
  final Color bg;
  final Color surface;
  final Color primary;
  final Color secondary;
  final Color accent;
  final Color text;
  final Color textMuted;
  final Color success;
  final Color warning;
  final Color danger;
  final bool isDark;

  const Palette({
    required this.bg,
    required this.surface,
    required this.primary,
    required this.secondary,
    required this.accent,
    required this.text,
    required this.textMuted,
    required this.success,
    required this.warning,
    required this.danger,
    this.isDark = false,
  });
}

/// پالت خنثی/روشن — داشبورد و حالت سرعتی و بازی مرحله‌ای.
const mobileLight = Palette(
  bg: Color(0xFFEFF6F7),
  surface: Color(0xFFFFFFFF),
  primary: Color(0xFF2F8FD8),
  secondary: Color(0xFFFF7A4D),
  accent: Color(0xFFFFC94D),
  text: Color(0xFF20303D),
  textMuted: Color(0xFF6B7A85),
  success: Color(0xFF2EB872),
  warning: Color(0xFFE8A93A),
  danger: Color(0xFFE05B5B),
);

/// دبستان — شاد، گرم و کارتونی: زرد/نارنجی/آبی روشن، خیلی رنگی.
const mobileElementary = Palette(
  bg: Color(0xFFFFF4D6),
  surface: Color(0xFFFFFFFF),
  primary: Color(0xFFFF9F43),
  secondary: Color(0xFF54C6EB),
  accent: Color(0xFFFF6B6B),
  text: Color(0xFF3A2E1F),
  textMuted: Color(0xFF8A7A5C),
  success: Color(0xFF3FBF6F),
  warning: Color(0xFFFFC94D),
  danger: Color(0xFFFF6B6B),
);

/// دبیرستان/کنکور — جدی، تیره و حرفه‌ای: سرمه‌ای تیره + طلایی.
const mobileHighschool = Palette(
  bg: Color(0xFF0E1B2B),
  surface: Color(0xFF16263B),
  primary: Color(0xFF2E7BD6),
  secondary: Color(0xFFC9A227),
  accent: Color(0xFF5FD0C4),
  text: Color(0xFFEAF1F8),
  textMuted: Color(0xFF8CA0B5),
  success: Color(0xFF3FBF6F),
  warning: Color(0xFFE8A93A),
  danger: Color(0xFFE2616B),
  isDark: true,
);

/// R8Force دسکتاپ — سرمه‌ای مداری + طلایی/فیروزه‌ای، همان حس موکاپ دسکتاپ.
const desktopR8 = Palette(
  bg: Color(0xFF0A1420),
  surface: Color(0xFF122033),
  primary: Color(0xFFC9A227),
  secondary: Color(0xFF2E7BD6),
  accent: Color(0xFF5FD0C4),
  text: Color(0xFFEAF1F8),
  textMuted: Color(0xFF8CA0B5),
  success: Color(0xFF3FBF6F),
  warning: Color(0xFFE8A93A),
  danger: Color(0xFFE2616B),
  isDark: true,
);

ThemeData buildThemeData(Palette p) {
  final base = p.isDark ? ThemeData.dark() : ThemeData.light();
  return base.copyWith(
    scaffoldBackgroundColor: p.bg,
    colorScheme: base.colorScheme.copyWith(
      primary: p.primary,
      secondary: p.secondary,
      surface: p.surface,
      error: p.danger,
    ),
    textTheme: base.textTheme.apply(
      bodyColor: p.text,
      displayColor: p.text,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: p.primary,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: p.text,
        side: BorderSide(color: p.textMuted.withOpacity(0.5)),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
    cardColor: p.surface,
    dividerColor: p.textMuted.withOpacity(0.2),
  );
}
