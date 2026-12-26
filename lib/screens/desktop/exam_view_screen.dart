import 'package:flutter/material.dart';

import '../../core/bank_repository.dart';
import '../../core/format.dart';
import '../../core/models.dart';
import '../../widgets/painters.dart';

/// صفحهٔ ۱۰ (دسکتاپ): نمای آزمون R8Force — کارت سوال طلایی روی پس‌زمینهٔ مدار،
/// در اندازهٔ کامل پنجرهٔ PC.
class DesktopExamViewScreen extends StatefulWidget {
  final String gradeStem;
  const DesktopExamViewScreen({super.key, required this.gradeStem});

  @override
  State<DesktopExamViewScreen> createState() => _DesktopExamViewScreenState();
}

class _DesktopExamViewScreenState extends State<DesktopExamViewScreen> {
  final repo = BankRepository.instance;
  List<McqQuestion> questions = [];
  int index = 0;
  int? chosen;
  bool showSolution = false;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final bank = await repo.loadGrade(widget.gradeStem);
    setState(() {
      questions = bank.allMcq;
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(backgroundColor: Color(0xFF0A1420), body: Center(child: CircularProgressIndicator()));
    }
    if (questions.isEmpty) {
      return Scaffold(
        backgroundColor: const Color(0xFF0A1420),
        body: CircuitBackground(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('سوالی برای این پایه پیدا نشد.', style: TextStyle(color: Colors.white)),
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('بازگشت')),
              ],
            ),
          ),
        ),
      );
    }
    final q = questions[index % questions.length];
    final progress = (index + 1) / questions.length;

    return Scaffold(
      body: CircuitBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const R8Logo(size: 48),
                    Text(
                      'نمای آزمون — ${repo.gradeLabel(widget.gradeStem)}',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 20),
                      overflow: TextOverflow.ellipsis,
                    ),
                    TextButton.icon(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_forward_rounded, color: Colors.white70),
                      label: const Text('بازگشت', style: TextStyle(color: Colors.white70)),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Expanded(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 820),
                      child: Container(
                        padding: const EdgeInsets.all(28),
                        decoration: BoxDecoration(
                          color: const Color(0xFF122033),
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(color: const Color(0xFFC9A227).withOpacity(0.6), width: 2),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                _tag('سوال ${toPersianDigits(index + 1)} از ${toPersianDigits(questions.length)}'),
                                const SizedBox(width: 8),
                                _tag('فصل ${toPersianDigits(q.chapterNumber)}: ${q.chapterTitle}'),
                                const Spacer(),
                                _tag('تستی'),
                              ],
                            ),
                            const SizedBox(height: 10),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: LinearProgressIndicator(
                                value: progress,
                                minHeight: 6,
                                backgroundColor: Colors.white12,
                                color: const Color(0xFFC9A227),
                              ),
                            ),
                            const SizedBox(height: 24),
                            Text(
                              'سوال ${toPersianDigits(index + 1)}: ${q.question}',
                              style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 22),
                            ...List.generate(q.options.length, (i) {
                              final selected = chosen == i;
                              final isAnswer = showSolution && i == q.correctIndex;
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(12),
                                  onTap: () => setState(() => chosen = i),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                                    decoration: BoxDecoration(
                                      color: isAnswer
                                          ? const Color(0xFF2E7BD6).withOpacity(0.25)
                                          : (selected ? const Color(0xFFC9A227).withOpacity(0.18) : Colors.white.withOpacity(0.03)),
                                      border: Border.all(
                                        color: isAnswer
                                            ? const Color(0xFF2E7BD6)
                                            : (selected ? const Color(0xFFC9A227) : Colors.white24),
                                      ),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      '${toPersianDigits(i + 1)}) ${q.options[i]}',
                                      style: const TextStyle(color: Colors.white, fontSize: 15),
                                    ),
                                  ),
                                ),
                              );
                            }),
                            const SizedBox(height: 10),
                            Align(
                              alignment: Alignment.center,
                              child: OutlinedButton.icon(
                                onPressed: () => setState(() => showSolution = !showSolution),
                                icon: const Icon(Icons.auto_awesome_rounded, color: Color(0xFFC9A227)),
                                label: const Text('نمایش راه‌حل و پاسخ نهایی', style: TextStyle(color: Color(0xFFC9A227))),
                                style: OutlinedButton.styleFrom(side: const BorderSide(color: Color(0xFFC9A227))),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    // در راست‌چین: دکمهٔ «سوال بعدی» اول اضافه می‌شود تا سمت راست بیفتد.
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFC9A227), foregroundColor: const Color(0xFF0A1420)),
                      onPressed: index < questions.length - 1
                          ? () => setState(() {
                                index++;
                                chosen = null;
                                showSolution = false;
                              })
                          : null,
                      child: const Text('سوال بعدی ←'),
                    ),
                    const Spacer(),
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(side: const BorderSide(color: Colors.white38)),
                      onPressed: index > 0
                          ? () => setState(() {
                                index--;
                                chosen = null;
                                showSolution = false;
                              })
                          : null,
                      child: const Text('سوال قبلی', style: TextStyle(color: Colors.white70)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _tag(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: Colors.white.withOpacity(0.06), borderRadius: BorderRadius.circular(8)),
      child: Text(text, style: const TextStyle(color: Colors.white70, fontSize: 11)),
    );
  }
}
