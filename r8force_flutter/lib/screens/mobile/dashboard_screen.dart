import 'package:flutter/material.dart';

import '../../core/bank_repository.dart';
import '../../core/format.dart';
import '../../core/models.dart';
import '../../core/theme.dart';
import '../../widgets/common.dart';
import 'speed_mode_screen.dart';
import 'game_map_screen.dart';

/// صفحهٔ ۱: داشبورد و دانلود بسته‌ها.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final repo = BankRepository.instance;
  List<String> grades = [];
  String? selectedStem;
  List<QuestionPackage> packages = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final list = await repo.listGradeFiles();
    final stem = selectedStem ?? list.first;
    final pkgs = await repo.packagesFor(stem);
    setState(() {
      grades = list;
      selectedStem = stem;
      packages = pkgs;
      loading = false;
    });
  }

  Future<void> _selectGrade(String stem) async {
    setState(() => loading = true);
    final pkgs = await repo.packagesFor(stem);
    setState(() {
      selectedStem = stem;
      packages = pkgs;
      loading = false;
    });
  }

  Future<void> _download(int index) async {
    await repo.setPackageDownloaded(selectedStem!, index);
    final pkgs = await repo.packagesFor(selectedStem!);
    setState(() => packages = pkgs);
  }

  @override
  Widget build(BuildContext context) {
    const palette = mobileLight;
    if (loading) {
      return Scaffold(backgroundColor: palette.bg, body: const Center(child: CircularProgressIndicator()));
    }
    final downloadedCount = packages.where((p) => p.downloaded).length;
    final totalQuestions = packages.fold<int>(0, (a, p) => a + p.questionIds.length);
    final downloadedQuestions = packages.where((p) => p.downloaded).fold<int>(0, (a, p) => a + p.questionIds.length);

    return Scaffold(
      backgroundColor: palette.bg,
      appBar: AppBar(
        backgroundColor: palette.surface,
        elevation: 0,
        foregroundColor: palette.text,
        automaticallyImplyLeading: false,
        title: Row(
          children: [
            Text('ریاضی‌پلاس', style: TextStyle(fontWeight: FontWeight.w800, color: palette.text)),
            const SizedBox(width: 6),
            const Text('🎒'),
          ],
        ),
      ),
      body: responsiveMobileBody(context, Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: DropdownButtonFormField<String>(
              value: selectedStem,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                isDense: true,
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              ),
              items: grades
                  .map((g) => DropdownMenuItem(value: g, child: Text(repo.gradeLabel(g))))
                  .toList(),
              onChanged: (v) {
                if (v != null) _selectGrade(v);
              },
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                Card2(
                  palette: palette,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'پیشرفت کلی: ${toPersianDigits(downloadedQuestions)} از ${toPersianDigits(totalQuestions)} سوال آماده',
                        style: TextStyle(color: palette.text, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Pill(
                          text: '${toPersianDigits(downloadedCount)} از ${toPersianDigits(packages.length)} بسته',
                          background: palette.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    GradientActionCard(
                      title: 'حالت بازی مرحله‌ای',
                      subtitle: 'مرحله — از ۲۰',
                      icon: Icons.public_rounded,
                      colors: const [Color(0xFF2F8FD8), Color(0xFF1C5FA0)],
                      onTap: () => Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => GameMapScreen(gradeStem: selectedStem!),
                      )),
                    ),
                    const SizedBox(width: 12),
                    GradientActionCard(
                      title: 'حالت سرعتی',
                      subtitle: 'رکورد: — ثانیه',
                      icon: Icons.timer_rounded,
                      colors: const [Color(0xFFFF7A4D), Color(0xFFE0502B)],
                      onTap: () => Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => SpeedModeScreen(gradeStem: selectedStem!),
                      )),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  'بسته‌های سوال (${toPersianDigits(packages.length)} بسته ۱۰۰تایی)',
                  style: TextStyle(color: palette.text, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                ...packages.map((p) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Card2(
                        palette: palette,
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 14,
                              backgroundColor: p.downloaded ? palette.success : palette.textMuted.withOpacity(0.3),
                              child: Icon(
                                p.downloaded ? Icons.check_rounded : Icons.download_rounded,
                                size: 16,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('بسته ${toPersianDigits(p.index)}',
                                      style: TextStyle(color: palette.text, fontWeight: FontWeight.w700)),
                                  Text(
                                    p.downloaded
                                        ? 'دانلود شده — ${toPersianDigits(p.questionIds.length)}/${toPersianDigits(p.questionIds.length)}'
                                        : 'برای دانلود ضربه بزنید (${toPersianDigits(p.questionIds.length)} سوال)',
                                    style: TextStyle(color: palette.textMuted, fontSize: 12),
                                  ),
                                ],
                              ),
                            ),
                            if (!p.downloaded)
                              TextButton(
                                onPressed: () => _download(p.index),
                                child: const Text('دانلود'),
                              ),
                          ],
                        ),
                      ),
                    )),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ],
      )),
      bottomNavigationBar: BottomNav(currentIndex: 0, palette: palette, onChanged: (_) {}),
    );
  }
}
