import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../widgets/common.dart';

import 'speed_mode_screen.dart';
import 'game_map_screen.dart';

/// صفحهٔ ۵: خانهٔ دبستان — شاد، کارتونی، رنگی (پایه‌های ۱ تا ۶).
/// عمداً خیلی متفاوت از صفحهٔ دبیرستان طراحی شده: پس‌زمینهٔ زرد گرم، فونت
/// درشت‌تر و گردتر، شکل‌های گرد تزئینی، و مسکات روباه به‌جای ربات رسمی.
class ElementaryHomeScreen extends StatelessWidget {
  final String gradeStem;
  const ElementaryHomeScreen({super.key, required this.gradeStem});

  @override
  Widget build(BuildContext context) {
    const palette = mobileElementary;
    return Scaffold(
      backgroundColor: palette.bg,
      body: responsiveMobileBody(context, SafeArea(
        child: Stack(
          children: [
            // دایره‌های تزئینی بزرگ، نماد فضای «بازی‌گونهٔ» دبستان
            Positioned(top: -40, left: -30, child: _blob(const Color(0x3354C6EB), 140)),
            Positioned(top: 120, right: -50, child: _blob(const Color(0x33FF6B6B), 110)),
            ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Row(
                  children: [
                    const CircleAvatar(radius: 28, backgroundColor: Colors.white, child: Text('🦊', style: TextStyle(fontSize: 28))),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('سلام پارسا! 🌞', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: palette.text)),
                          Text('آماده‌ای؟', style: TextStyle(color: palette.textMuted)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Card2(
                  palette: palette,
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    children: [
                      const Text('⭐', style: TextStyle(fontSize: 28)),
                      const SizedBox(width: 10),
                      Text('امتیاز شما: ۴۵۰', style: TextStyle(color: palette.text, fontWeight: FontWeight.w800, fontSize: 16)),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                _bigChoice(
                  context,
                  color: const Color(0xFF54C6EB),
                  emoji: '🏰',
                  title: 'بازی مرحله‌ای: سفر در جنگل اعداد',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => GameMapScreen(gradeStem: gradeStem)),
                  ),
                ),
                const SizedBox(height: 12),
                _bigChoice(
                  context,
                  color: const Color(0xFFFF9F43),
                  emoji: '⏱️',
                  title: 'مسابقهٔ سرعتی (ساعت شنی)',
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => SpeedModeScreen(gradeStem: gradeStem)),
                  ),
                ),
                const SizedBox(height: 20),
                Text('بسته‌های سوال', style: TextStyle(color: palette.text, fontWeight: FontWeight.w800, fontSize: 15)),
                const SizedBox(height: 10),
                _chapterRow(palette, '🍫 بسته: شکلات‌ها و کسرها', 'آمادهٔ بازی'),
                _chapterRow(palette, '➗ بسته: ضرب و تقسیم', 'دانلود'),
              ],
            ),
          ],
        ),
      )),
      bottomNavigationBar: BottomNav(currentIndex: 0, palette: palette, onChanged: (_) {}),
    );
  }

  Widget _blob(Color color, double size) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      );

  Widget _bigChoice(BuildContext context,
      {required Color color, required String emoji, required String title, required VoidCallback onTap}) {
    return InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(22),
          boxShadow: [BoxShadow(color: color.withOpacity(0.4), blurRadius: 10, offset: const Offset(0, 6))],
        ),
        child: Row(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 30)),
            const SizedBox(width: 14),
            Expanded(
              child: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16)),
            ),
            const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 18),
          ],
        ),
      ),
    );
  }

  Widget _chapterRow(Palette palette, String title, String status) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card2(
        palette: palette,
        child: Row(
          children: [
            Expanded(child: Text(title, style: TextStyle(color: palette.text, fontWeight: FontWeight.w700))),
            Pill(text: status, background: palette.secondary),
          ],
        ),
      ),
    );
  }
}
