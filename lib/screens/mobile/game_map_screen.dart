import 'package:flutter/material.dart';

import '../../core/bank_repository.dart';
import '../../core/format.dart';
import '../../core/models.dart';
import '../../core/theme.dart';
import '../../widgets/common.dart';
import '../../widgets/painters.dart';
import 'game_problem_screen.dart';

/// صفحهٔ ۳: نقشهٔ بازی مرحله‌ای (۲۰ مرحله، زیگزاگ، قفل/باز/تکمیل‌شده).
class GameMapScreen extends StatefulWidget {
  final String gradeStem;
  const GameMapScreen({super.key, required this.gradeStem});

  @override
  State<GameMapScreen> createState() => _GameMapScreenState();
}

class _GameMapScreenState extends State<GameMapScreen> {
  final repo = BankRepository.instance;
  GameProgress? progress;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final p = await repo.gameProgress(widget.gradeStem);
    setState(() => progress = p);
  }

  @override
  Widget build(BuildContext context) {
    const palette = mobileHighschool;
    if (progress == null) {
      return Scaffold(backgroundColor: palette.bg, body: const Center(child: CircularProgressIndicator()));
    }
    final totalStars = progress!.totalStars;
    const maxStars = BankRepository.totalStages * 3;

    return Scaffold(
      backgroundColor: const Color(0xFF0E3B2E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0E3B2E),
        elevation: 0,
        foregroundColor: Colors.white,
        leading: IconButton(icon: const Icon(Icons.arrow_forward_rounded), onPressed: () => Navigator.pop(context)),
        title: const Text('نقشهٔ بازی - دنیای ریاضی', style: TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(left: 12),
            child: Center(
              child: Pill(
                text: '${toPersianDigits(totalStars)} از ${toPersianDigits(maxStars)} ⭐',
                background: const Color(0xFFFFC94D),
                foreground: const Color(0xFF3A2E1F),
              ),
            ),
          ),
        ],
      ),
      body: responsiveMobileBody(context, ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
        itemCount: BankRepository.totalStages,
        itemBuilder: (context, i) {
          final stage = i + 1;
          final locked = stage > progress!.currentStage;
          final stars = progress!.starsByStage[stage] ?? 0;
          final alignRight = i.isEven;
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Row(
              mainAxisAlignment: alignRight ? MainAxisAlignment.start : MainAxisAlignment.end,
              children: [
                StageNode(
                  stage: stage,
                  locked: locked,
                  current: stage == progress!.currentStage,
                  stars: stars,
                  onTap: () async {
                    await Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => GameProblemScreen(gradeStem: widget.gradeStem, stage: stage),
                    ));
                    _load();
                  },
                ),
              ],
            ),
          );
        },
      )),
    );
  }
}
