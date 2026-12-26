import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/bank_repository.dart';
import '../../core/format.dart';
import '../../core/models.dart';
import '../../core/theme.dart';
import '../../widgets/common.dart';
import 'report_card_screen.dart';

/// صفحهٔ ۷: شبیه‌ساز پاسخ‌برگ کنکور — ۵۵ دقیقه، ۵۰ سوال، برگهٔ پاسخ حبابی.
class ExamSimulatorScreen extends StatefulWidget {
  final String gradeStem;
  const ExamSimulatorScreen({super.key, required this.gradeStem});

  @override
  State<ExamSimulatorScreen> createState() => _ExamSimulatorScreenState();
}

class _ExamSimulatorScreenState extends State<ExamSimulatorScreen> {
  static const totalSeconds = 55 * 60;
  static const questionCount = 50;

  final repo = BankRepository.instance;
  List<McqQuestion> questions = [];
  final Map<String, int> answers = {};
  int current = 0;
  int remaining = totalSeconds;
  Timer? timer;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final qs = await repo.downloadedQuestions(widget.gradeStem);
    var mcqs = qs.whereType<McqQuestion>().toList();
    if (mcqs.isEmpty) {
      final bank = await repo.loadGrade(widget.gradeStem);
      mcqs = bank.allMcq;
    }
    mcqs = mcqs.take(questionCount).toList();
    setState(() {
      questions = mcqs;
      loading = false;
    });
    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (remaining <= 1) {
        t.cancel();
        _submit();
      } else {
        setState(() => remaining--);
      }
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  void _submit() {
    timer?.cancel();
    Navigator.of(context).pushReplacement(MaterialPageRoute(
      builder: (_) => ReportCardScreen(gradeStem: widget.gradeStem, questions: questions, answers: Map.of(answers)),
    ));
  }

  @override
  Widget build(BuildContext context) {
    const palette = mobileHighschool;
    if (loading) {
      return Scaffold(backgroundColor: palette.bg, body: const Center(child: CircularProgressIndicator()));
    }
    if (questions.isEmpty) {
      return Scaffold(
        backgroundColor: palette.bg,
        appBar: TopBar(title: 'شبیه‌ساز پاسخ‌برگ کنکور', palette: palette, showBack: true, onBack: () => Navigator.pop(context)),
        body: const Center(child: Text('سوالی در دسترس نیست — ابتدا یک بسته دانلود کن.')),
      );
    }
    final answeredCount = answers.length;
    final minutes = (remaining ~/ 60).toString().padLeft(2, '0');
    final secs = (remaining % 60).toString().padLeft(2, '0');

    return Scaffold(
      backgroundColor: palette.bg,
      appBar: TopBar(title: 'شبیه‌ساز پاسخ‌برگ کنکور', palette: palette, showBack: true, onBack: () => Navigator.pop(context)),
      body: responsiveMobileBody(context, Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('زمان باقی‌مانده: ${toPersianDigits('$minutes:$secs')}', style: TextStyle(color: palette.text, fontWeight: FontWeight.w700)),
                Text('پاسخ‌داده‌شده: ${toPersianDigits(answeredCount)} از ${toPersianDigits(questions.length)}', style: TextStyle(color: palette.textMuted)),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              itemCount: questions.length,
              itemBuilder: (context, i) {
                final q = questions[i];
                final chosen = answers[q.id];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card2(
                    palette: palette,
                    onTap: () => setState(() => current = i),
                    child: Row(
                      children: [
                        CircleAvatar(
                          radius: 14,
                          backgroundColor: current == i ? palette.primary : palette.textMuted.withOpacity(0.3),
                          child: Text(toPersianDigits(i + 1), style: const TextStyle(color: Colors.white, fontSize: 11)),
                        ),
                        const SizedBox(width: 10),
                        ...List.generate(4, (b) {
                          final selected = chosen == b;
                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: GestureDetector(
                              onTap: () => setState(() => answers[q.id] = b),
                              child: CircleAvatar(
                                radius: 13,
                                backgroundColor: selected ? palette.secondary : palette.bg,
                                child: Text(toPersianDigits(b + 1), style: TextStyle(color: selected ? Colors.white : palette.textMuted, fontSize: 11)),
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                // در راست‌چین: دکمهٔ «بعدی» باید اول اضافه شود تا سمت راست بیفتد.
                Expanded(
                  child: ElevatedButton(
                    onPressed: current < questions.length - 1 ? () => setState(() => current++) : null,
                    child: const Text('سوال بعدی'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton(
                    onPressed: current > 0 ? () => setState(() => current--) : null,
                    child: const Text('سوال قبلی'),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: palette.success),
                onPressed: _submit,
                child: const Text('ثبت نهایی و صدور کارنامه'),
              ),
            ),
          ),
        ],
      )),
    );
  }
}
