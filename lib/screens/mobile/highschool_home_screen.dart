import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../widgets/common.dart';
import 'speed_mode_screen.dart';
import 'exam_simulator_screen.dart';

/// صفحهٔ ۶: خانهٔ دبیرستان و کنکور — جدی، تیره، حرفه‌ای.
/// در تضاد آگاهانه با صفحهٔ دبستان: پس‌زمینهٔ سرمه‌ای تیره به‌جای زرد روشن،
/// بدون شکل‌های گرد تزئینی و ایموجی شاد، تایپوگرافی فشرده‌تر و آماری،
/// و اکشن‌های اصلی به شکل ردیف‌های فهرستی رسمی به‌جای کارت‌های بزرگ رنگی.
class HighschoolHomeScreen extends StatelessWidget {
  final String gradeStem;
  const HighschoolHomeScreen({super.key, required this.gradeStem});

  @override
  Widget build(BuildContext context) {
    const palette = mobileHighschool;
    return Scaffold(
      backgroundColor: palette.bg,
      body: responsiveMobileBody(context, SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Row(
              children: [
                CircleAvatar(radius: 26, backgroundColor: palette.primary.withOpacity(0.2), child: const Icon(Icons.person_rounded, color: Colors.white)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('ریاضیات دوازدهم تجربی', style: TextStyle(color: palette.text, fontWeight: FontWeight.w800, fontSize: 15)),
                      Text('کنکور ۱۴۰۶', style: TextStyle(color: palette.textMuted, fontSize: 12)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            LinearProgressIndicator(
              value: 0.64,
              backgroundColor: palette.textMuted.withOpacity(0.2),
              color: palette.secondary,
              minHeight: 6,
              borderRadius: BorderRadius.circular(4),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(child: _statBox(palette, 'درصد هدف', '%۷۵')),
                const SizedBox(width: 10),
                Expanded(child: _statBox(palette, 'میانگین تراز', '۶۲۰۰')),
                const SizedBox(width: 10),
                Expanded(child: _statBox(palette, 'پیشرفت آزمون‌ها', '۲۴')),
              ],
            ),
            const SizedBox(height: 20),
            _actionRow(
              context,
              icon: Icons.local_fire_department_rounded,
              iconColor: palette.secondary,
              title: 'آزمون سرعتی کنکوری (فشار ۴ دقیقه)',
              subtitle: 'رکورد: ۸۲٪',
              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => SpeedModeScreen(gradeStem: gradeStem))),
            ),
            _actionRow(
              context,
              icon: Icons.fact_check_rounded,
              iconColor: palette.primary,
              title: 'شبیه‌ساز پاسخ‌برگ کنکور',
              subtitle: 'آزمون آزمایشی جامع',
              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => ExamSimulatorScreen(gradeStem: gradeStem))),
            ),
            _actionRow(
              context,
              icon: Icons.insights_rounded,
              iconColor: palette.accent,
              title: 'مسائل تشریحی و مرحله‌ای',
              subtitle: 'تحلیل گام‌به‌گام',
              onTap: () {},
            ),
            const SizedBox(height: 18),
            Text('بسته‌های سوال و فصل‌ها', style: TextStyle(color: palette.text, fontWeight: FontWeight.w800)),
            const SizedBox(height: 10),
            _chapterRow(palette, 'بسته ۱: حد و مشتق (تستی + پاسخبرگ)'),
            _chapterRow(palette, 'بسته ۲: هندسه تحلیلی'),
            _chapterRow(palette, 'بسته ۳: احتمال و آمار'),
          ],
        ),
      )),
      bottomNavigationBar: BottomNav(currentIndex: 1, palette: palette, onChanged: (_) {}),
    );
  }

  Widget _statBox(Palette palette, String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(color: palette.surface, borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: [
          Text(value, style: TextStyle(color: palette.secondary, fontWeight: FontWeight.w800, fontSize: 16)),
          const SizedBox(height: 4),
          Text(label, style: TextStyle(color: palette.textMuted, fontSize: 11)),
        ],
      ),
    );
  }

  Widget _actionRow(BuildContext context,
      {required IconData icon, required Color iconColor, required String title, required String subtitle, required VoidCallback onTap}) {
    const palette = mobileHighschool;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: palette.surface, borderRadius: BorderRadius.circular(14)),
          child: Row(
            children: [
              Icon(icon, color: iconColor),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: TextStyle(color: palette.text, fontWeight: FontWeight.w700, fontSize: 13)),
                    Text(subtitle, style: TextStyle(color: palette.textMuted, fontSize: 11)),
                  ],
                ),
              ),
              Icon(Icons.arrow_back_ios_new_rounded, color: palette.textMuted, size: 14),
            ],
          ),
        ),
      ),
    );
  }

  Widget _chapterRow(Palette palette, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: palette.surface, borderRadius: BorderRadius.circular(10)),
        child: Row(
          children: [
            Expanded(child: Text(title, style: TextStyle(color: palette.text, fontSize: 12))),
            Icon(Icons.download_rounded, color: palette.textMuted, size: 16),
          ],
        ),
      ),
    );
  }
}
