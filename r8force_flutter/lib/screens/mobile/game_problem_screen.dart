import 'package:flutter/material.dart';

import '../../core/bank_repository.dart';
import '../../core/format.dart';
import '../../core/models.dart';
import '../../core/theme.dart';
import '../../widgets/common.dart';

/// صفحهٔ ۴: یک مرحله از بازی — ۱۰ سوال، جان، ستاره، و بازخورد مسکات.
class GameProblemScreen extends StatefulWidget {
  final String gradeStem;
  final int stage;
  const GameProblemScreen({super.key, required this.gradeStem, required this.stage});

  @override
  State<GameProblemScreen> createState() => _GameProblemScreenState();
}

class _GameProblemScreenState extends State<GameProblemScreen> {
  final repo = BankRepository.instance;
  List<Object> questions = [];
  int index = 0;
  int lives = 3;
  int points = 0;
  int correctCount = 0;
  int? chosenIndex;
  bool revealed = false;
  bool loading = true;
  bool showHint = false;
  String mascotText = 'آمادهٔ شروع مرحله‌ای؟';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final qs = await repo.stageQuestions(widget.gradeStem, widget.stage);
    setState(() {
      questions = qs;
      loading = false;
    });
  }

  void _answerMcq(int i, McqQuestion q) {
    if (chosenIndex != null) return;
    final correct = i == q.correctIndex;
    setState(() {
      chosenIndex = i;
      if (correct) {
        correctCount++;
        points += 20;
        mascotText = 'عالی بود! ${toPersianDigits(correctCount)} درست تا الان.';
      } else {
        lives = (lives - 1).clamp(0, 3);
        mascotText = 'اشکالی نداره، جواب درست رو ببین و برو جلو.';
      }
    });
  }

  void _revealProblem(bool consideredCorrect) {
    if (revealed) return;
    setState(() {
      revealed = true;
      if (consideredCorrect) {
        correctCount++;
        points += 20;
      } else {
        lives = (lives - 1).clamp(0, 3);
      }
    });
  }

  Future<void> _next() async {
    if (lives <= 0 || index >= questions.length - 1) {
      final stars = correctCount >= 9 ? 3 : (correctCount >= 7 ? 2 : (correctCount >= 4 ? 1 : 0));
      await repo.completeStage(widget.gradeStem, widget.stage, lives <= 0 ? 0 : stars);
      if (!mounted) return;
      _showResultDialog(stars);
      return;
    }
    setState(() {
      index++;
      chosenIndex = null;
      revealed = false;
      showHint = false;
      mascotText = 'سوال بعدی! با دقت بخون.';
    });
  }

  void _showResultDialog(int stars) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: Text(lives <= 0 ? 'جان‌ها تموم شد 😢' : 'مرحله تموم شد! 🎉'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                3,
                (i) => Icon(Icons.star_rounded, color: i < stars ? const Color(0xFFFFC94D) : Colors.grey.shade300, size: 32),
              ),
            ),
            const SizedBox(height: 10),
            Text('${toPersianDigits(correctCount)} از ${toPersianDigits(questions.length)} درست، امتیاز: ${toPersianDigits(points)}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pop(context);
            },
            child: const Text('بازگشت به نقشه'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const palette = mobileLight;
    if (loading) {
      return Scaffold(backgroundColor: palette.bg, body: const Center(child: CircularProgressIndicator()));
    }
    if (questions.isEmpty) {
      return Scaffold(
        backgroundColor: palette.bg,
        appBar: TopBar(title: 'مرحله ${toPersianDigits(widget.stage)}', palette: palette, showBack: true, onBack: () => Navigator.pop(context)),
        body: const Center(child: Text('سوالی برای این مرحله پیدا نشد.')),
      );
    }

    final q = questions[index];
    final mcq = q is McqQuestion ? q : null;
    final prob = q is ProblemQuestion ? q : null;
    final questionText = mcq?.question ?? prob?.question ?? '';
    final hint = mcq?.hint ?? prob?.hint;

    return Scaffold(
      backgroundColor: palette.bg,
      appBar: TopBar(
        title: 'مرحله ${toPersianDigits(widget.stage)}',
        palette: palette,
        showBack: true,
        onBack: () => Navigator.pop(context),
      ),
      body: responsiveMobileBody(context, Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: List.generate(
                    3,
                    (i) => Icon(
                      Icons.favorite_rounded,
                      color: i < lives ? Colors.redAccent : Colors.grey.shade300,
                      size: 20,
                    ),
                  ),
                ),
                Pill(text: toPersianDigits(points), background: const Color(0xFFFFC94D), foreground: const Color(0xFF3A2E1F)),
                Text(
                  'مسئله ${toPersianDigits(index + 1)} از ${toPersianDigits(questions.length)}',
                  style: TextStyle(color: palette.textMuted, fontSize: 12),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Card2(
              palette: palette,
              child: Text(questionText, style: TextStyle(color: palette.text, fontSize: 16, fontWeight: FontWeight.w700)),
            ),
            const SizedBox(height: 10),
            if (hint != null && hint.isNotEmpty)
              Align(
                alignment: Alignment.centerRight,
                child: OutlinedButton.icon(
                  onPressed: () => setState(() => showHint = !showHint),
                  icon: const Icon(Icons.lightbulb_outline_rounded, size: 18),
                  label: const Text('راهنمایی'),
                ),
              ),
            if (showHint && hint != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(hint, style: TextStyle(color: palette.textMuted, fontStyle: FontStyle.italic)),
              ),
            const SizedBox(height: 16),
            Expanded(
              child: mcq != null
                  ? GridView.count(
                      crossAxisCount: 2,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      childAspectRatio: 2.4,
                      children: List.generate(mcq.options.length, (i) {
                        Color bg = palette.surface;
                        Color fg = palette.text;
                        if (chosenIndex != null) {
                          if (i == mcq.correctIndex) {
                            bg = palette.success;
                            fg = Colors.white;
                          } else if (i == chosenIndex) {
                            bg = palette.danger;
                            fg = Colors.white;
                          }
                        }
                        return ElevatedButton(
                          onPressed: () => _answerMcq(i, mcq),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: bg,
                            foregroundColor: fg,
                            elevation: 1,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: BorderSide(color: palette.textMuted.withOpacity(0.25)),
                            ),
                          ),
                          child: Text(mcq.options[i], style: const TextStyle(fontWeight: FontWeight.w700)),
                        );
                      }),
                    )
                  : Column(
                      children: [
                        if (revealed)
                          Expanded(
                            child: SingleChildScrollView(
                              child: Card2(
                                palette: palette,
                                child: Text('راه‌حل: ${prob?.solution ?? ""}', style: TextStyle(color: palette.text)),
                              ),
                            ),
                          )
                        else
                          Expanded(child: Container()),
                        if (!revealed)
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: () => _revealProblem(true),
                                  style: ElevatedButton.styleFrom(backgroundColor: palette.success),
                                  child: const Text('خودم درست حل کردم'),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () => _revealProblem(false),
                                  child: const Text('نمایش راه‌حل'),
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
            ),
            const SizedBox(height: 10),
            MascotBubble(text: mascotText, palette: palette, emoji: '🤖'),
            const SizedBox(height: 10),
            if (chosenIndex != null || revealed)
              ElevatedButton(onPressed: _next, child: const Text('سوال بعدی')),
          ],
        ),
      )),
    );
  }
}
