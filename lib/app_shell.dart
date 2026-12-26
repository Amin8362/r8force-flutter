import 'package:flutter/material.dart';

import 'core/bank_repository.dart';
import 'screens/mobile/dashboard_screen.dart';
import 'screens/mobile/speed_mode_screen.dart';
import 'screens/mobile/game_map_screen.dart';
import 'screens/mobile/game_problem_screen.dart';
import 'screens/mobile/elementary_home_screen.dart';
import 'screens/mobile/highschool_home_screen.dart';
import 'screens/mobile/exam_simulator_screen.dart';
import 'screens/mobile/report_card_screen.dart';
import 'screens/desktop/start_screen.dart';
import 'screens/desktop/exam_view_screen.dart';

/// گالری/پوستهٔ اصلی اپ — معادل app/main_window.py در نسخهٔ پایتون: یک
/// نوار کناری که هر ۱۰ صفحه را برای تست و توسعه در کنار هم نشان می‌دهد.
/// در اپ واقعی (پس از این مرحلهٔ پیش‌نمایش)، معمولاً مسیر ورود کاربر فقط
/// DesktopStartScreen (دسکتاپ) یا DashboardScreen (موبایل) خواهد بود؛ این
/// گالری برای توسعه، تست و دمو نگه داشته شده است.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int selected = 0;
  String? firstGrade;
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final grades = await BankRepository.instance.listGradeFiles();
    setState(() {
      firstGrade = grades.first;
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final grade = firstGrade!;
    final pages = <(String, Widget)>[
      ('۱ · داشبورد و دانلود بسته‌ها', const DashboardScreen()),
      ('۲ · حالت سرعتی (زمان‌دار)', SpeedModeScreen(gradeStem: grade)),
      ('۳ · نقشهٔ بازی مرحله‌ای', GameMapScreen(gradeStem: grade)),
      ('۴ · بازی تعاملی (مسئله با شکل)', GameProblemScreen(gradeStem: grade, stage: 1)),
      ('۵ · دبستان (شاد و کارتونی)', ElementaryHomeScreen(gradeStem: grade)),
      ('۶ · دبیرستان (جدی و کنکوری)', HighschoolHomeScreen(gradeStem: grade)),
      ('۷ · شبیه‌ساز پاسخ‌برگ کنکور', ExamSimulatorScreen(gradeStem: grade)),
      ('۸ · کارنامه و تحلیل آزمون', const _ReportCardPreview()),
      ('۹ · R8Force — شروع', const DesktopStartScreen()),
      ('۱۰ · R8Force — نمای آزمون', DesktopExamViewScreen(gradeStem: grade)),
    ];

    final isWide = MediaQuery.of(context).size.width > 900;

    return Scaffold(
      body: Row(
        children: [
          if (isWide)
            NavigationRail(
              selectedIndex: selected,
              onDestinationSelected: (i) => setState(() => selected = i),
              labelType: NavigationRailLabelType.none,
              backgroundColor: const Color(0xFF0E1B2B),
              selectedIconTheme: const IconThemeData(color: Color(0xFFC9A227)),
              unselectedIconTheme: const IconThemeData(color: Colors.white54),
              extended: true,
              minExtendedWidth: 260,
              destinations: pages
                  .map((p) => NavigationRailDestination(
                        icon: const Icon(Icons.circle_outlined, size: 10),
                        selectedIcon: const Icon(Icons.circle, size: 10),
                        label: Text(p.$1, style: const TextStyle(color: Colors.white, fontSize: 12)),
                      ))
                  .toList(),
            ),
          Expanded(
            child: IndexedStack(
              index: selected,
              children: pages.map((p) => p.$2).toList(),
            ),
          ),
        ],
      ),
      drawer: isWide
          ? null
          : Drawer(
              child: ListView(
                children: pages
                    .asMap()
                    .entries
                    .map((e) => ListTile(
                          title: Text(e.value.$1),
                          selected: e.key == selected,
                          onTap: () {
                            setState(() => selected = e.key);
                            Navigator.pop(context);
                          },
                        ))
                    .toList(),
              ),
            ),
      floatingActionButton: isWide
          ? null
          : Builder(
              builder: (ctx) => FloatingActionButton.small(
                onPressed: () => Scaffold.of(ctx).openDrawer(),
                child: const Icon(Icons.menu_rounded),
              ),
            ),
    );
  }
}

/// چون ReportCardScreen به یک آزمون واقعاً پاسخ‌داده‌شده نیاز دارد، برای گالری
/// یک دادهٔ نمونه (چند سوال اول پایهٔ انتخاب‌شده با پاسخ‌های فرضی) می‌سازیم.
class _ReportCardPreview extends StatelessWidget {
  const _ReportCardPreview();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: () async {
        final grades = await BankRepository.instance.listGradeFiles();
        final bank = await BankRepository.instance.loadGrade(grades.first);
        final qs = bank.allMcq.take(20).toList();
        final answers = <String, int>{
          for (var i = 0; i < qs.length; i++)
            if (i % 3 != 0) qs[i].id: qs[i].correctIndex,
        };
        return (qs, answers);
      }(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        final (qs, answers) = snapshot.data!;
        return ReportCardScreen(gradeStem: '', questions: qs, answers: answers);
      },
    );
  }
}
