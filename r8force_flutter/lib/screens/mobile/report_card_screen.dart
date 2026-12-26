import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../core/models.dart';
import '../../core/theme.dart';
import '../../widgets/common.dart';
import '../../widgets/painters.dart';

/// صفحهٔ ۸: کارنامه و تحلیل آزمون — بر اساس پاسخ‌های واقعی شبیه‌ساز کنکور.
class ReportCardScreen extends StatelessWidget {
  final String gradeStem;
  final List<McqQuestion> questions;
  final Map<String, int> answers;

  const ReportCardScreen({
    super.key,
    required this.gradeStem,
    required this.questions,
    required this.answers,
  });

  @override
  Widget build(BuildContext context) {
    const palette = mobileHighschool;
    final total = questions.length;
    var correct = 0;
    var wrong = 0;
    var blank = 0;
    final byChapter = <String, List<bool>>{};

    for (final q in questions) {
      final chosen = answers[q.id];
      final isCorrect = chosen != null && chosen == q.correctIndex;
      if (chosen == null) {
        blank++;
      } else if (isCorrect) {
        correct++;
      } else {
        wrong++;
      }
      byChapter.putIfAbsent(q.chapterTitle, () => []).add(isCorrect);
    }
    final percent = total == 0 ? 0 : ((correct / total) * 100).round();

    return Scaffold(
      backgroundColor: palette.bg,
      appBar: TopBar(title: 'کارنامه و تحلیل آزمون', palette: palette, showBack: true, onBack: () => Navigator.pop(context)),
      body: responsiveMobileBody(context, ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: Card2(
              palette: palette,
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Text('ریاضی', style: TextStyle(color: palette.text, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 10),
                  DonutChart(
                    percent: percent,
                    subText: '${toPersianDigits(correct)} از ${toPersianDigits(total)}',
                    palette: palette,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _statBox(palette, 'بدون پاسخ', toPersianDigits(blank))),
              const SizedBox(width: 10),
              Expanded(child: _statBox(palette, 'غلط', toPersianDigits(wrong))),
              const SizedBox(width: 10),
              Expanded(child: _statBox(palette, 'درست', toPersianDigits(correct))),
            ],
          ),
          const SizedBox(height: 20),
          Text('کارنامهٔ تحلیل آزمون به تفکیک فصل', style: TextStyle(color: palette.text, fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          ...byChapter.entries.map((e) {
            final results = e.value;
            final p = (results.where((r) => r).length / results.length * 100).round();
            final label = p >= 70 ? 'قوی' : (p >= 40 ? 'نیاز به تمرین' : 'ضعیف');
            final color = p >= 70 ? palette.success : (p >= 40 ? palette.warning : palette.danger);
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${e.key}: ${toPersianDigits(p)}٪ ($label)', style: TextStyle(color: palette.text, fontSize: 12)),
                  const SizedBox(height: 4),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: p / 100,
                      minHeight: 8,
                      backgroundColor: palette.textMuted.withOpacity(0.2),
                      color: color,
                    ),
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(onPressed: () {}, child: const Text('تحلیل و مرور سوالات اشتباه')),
          ),
        ],
      )),
    );
  }

  Widget _statBox(Palette palette, String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(color: palette.surface, borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: [
          Text(value, style: TextStyle(color: palette.text, fontWeight: FontWeight.w800, fontSize: 16)),
          const SizedBox(height: 4),
          Text(label, style: TextStyle(color: palette.textMuted, fontSize: 11)),
        ],
      ),
    );
  }
}
