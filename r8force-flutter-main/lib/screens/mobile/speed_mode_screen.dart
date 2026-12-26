import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/bank_repository.dart';
import '../../core/format.dart';
import '../../core/models.dart';
import '../../core/theme.dart';
import '../../widgets/common.dart';
import '../../widgets/painters.dart';

/// صفحهٔ ۲: حالت سرعتی (۱۲۰ ثانیه، سوالات چندگزینه‌ای از بسته‌های دانلودشده).
class SpeedModeScreen extends StatefulWidget {
  final String gradeStem;
  const SpeedModeScreen({super.key, required this.gradeStem});

  @override
  State<SpeedModeScreen> createState() => _SpeedModeScreenState();
}

class _SpeedModeScreenState extends State<SpeedModeScreen> {
  static const totalSeconds = 120;
  final repo = BankRepository.instance;

  List<McqQuestion> pool = [];
  int poolIndex = 0;
  int score = 0;
  int combo = 0;
  int answered = 0;
  int remaining = totalSeconds;
  Timer? timer;
  int? chosenIndex;
  bool loading = true;
  bool finished = false;
  String mascotText = 'بزن بریم! سریع و درست جواب بده.';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final qs = await repo.downloadedQuestions(widget.gradeStem);
    final mcqs = qs.whereType<McqQuestion>().toList()..shuffle(Random());
    setState(() {
      pool = mcqs;
      loading = false;
    });
    _startTimer();
  }

  void _startTimer() {
    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (remaining <= 1) {
        t.cancel();
        setState(() {
          remaining = 0;
          finished = true;
        });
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

  void _answer(int idx) {
    if (chosenIndex != null || pool.isEmpty) return;
    final q = pool[poolIndex % pool.length];
    final correct = idx == q.correctIndex;
    setState(() {
      chosenIndex = idx;
      answered++;
      if (correct) {
        combo++;
        score += 10 + (combo * 2);
        mascotText = combo >= 3 ? 'عالی! ترکیبی ۴x 🔥' : 'آفرین، درسته!';
      } else {
        combo = 0;
        mascotText = 'اشکالی نداره، سوال بعدی رو درست بزن.';
      }
    });
    Future.delayed(const Duration(milliseconds: 600), () {
      if (!mounted) return;
      setState(() {
        poolIndex++;
        chosenIndex = null;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    const palette = mobileLight;
    if (loading) {
      return Scaffold(backgroundColor: palette.bg, body: const Center(child: CircularProgressIndicator()));
    }
    if (pool.isEmpty) {
      return Scaffold(
        backgroundColor: palette.bg,
        appBar: TopBar(title: 'حالت سرعتی', palette: palette, showBack: true, onBack: () => Navigator.pop(context)),
        body: const Center(child: Text('هنوز بسته‌ای دانلود نشده — از داشبورد یک بسته دانلود کن.')),
      );
    }
    if (finished) {
      return Scaffold(
        backgroundColor: palette.bg,
        appBar: TopBar(title: 'پایان چالش سرعتی', palette: palette, showBack: true, onBack: () => Navigator.pop(context)),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('امتیاز نهایی: ${toPersianDigits(score)}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              Text('${toPersianDigits(answered)} سوال پاسخ داده شد', style: TextStyle(color: palette.textMuted)),
              const SizedBox(height: 20),
              ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text('بازگشت به داشبورد')),
            ],
          ),
        ),
      );
    }

    final q = pool[poolIndex % pool.length];
    final minutes = (remaining ~/ 60).toString().padLeft(2, '0');
    final secs = (remaining % 60).toString().padLeft(2, '0');

    return Scaffold(
      backgroundColor: palette.bg,
      appBar: TopBar(
        title: 'حالت سرعتی - چالش ۲ دقیقه‌ای',
        palette: palette,
        showBack: true,
        onBack: () => Navigator.pop(context),
      ),
      body: responsiveMobileBody(context, Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('امتیاز: ${toPersianDigits(score)}', style: TextStyle(color: palette.text, fontWeight: FontWeight.w700)),
                if (combo >= 2) Pill(text: 'Combo x${toPersianDigits(combo)} 🔥', background: palette.secondary),
              ],
            ),
            const SizedBox(height: 16),
            CircularTimer(
              progress: remaining / totalSeconds,
              label: toPersianDigits('$minutes:$secs'),
              ringColor: remaining < 20 ? palette.danger : palette.secondary,
            ),
            const SizedBox(height: 24),
            Card2(
              palette: palette,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('سوال ${toPersianDigits(poolIndex + 1)}:', style: TextStyle(color: palette.textMuted, fontSize: 12)),
                  const SizedBox(height: 6),
                  Text(q.question, style: TextStyle(color: palette.text, fontSize: 16, fontWeight: FontWeight.w700)),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 2.4,
                children: List.generate(q.options.length, (i) {
                  Color bg = palette.surface;
                  Color fg = palette.text;
                  if (chosenIndex != null) {
                    if (i == q.correctIndex) {
                      bg = palette.success;
                      fg = Colors.white;
                    } else if (i == chosenIndex) {
                      bg = palette.danger;
                      fg = Colors.white;
                    }
                  }
                  return ElevatedButton(
                    onPressed: () => _answer(i),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: bg,
                      foregroundColor: fg,
                      elevation: 1,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(color: palette.textMuted.withOpacity(0.25)),
                      ),
                    ),
                    child: Text(q.options[i], style: const TextStyle(fontWeight: FontWeight.w700)),
                  );
                }),
              ),
            ),
            const SizedBox(height: 10),
            MascotBubble(text: mascotText, palette: palette, emoji: '🤖'),
            const SizedBox(height: 6),
            Text('${toPersianDigits(answered)} از ${toPersianDigits(pool.length)} سوال', style: TextStyle(color: palette.textMuted, fontSize: 12)),
          ],
        ),
      )),
    );
  }
}
