import 'package:flutter/material.dart';

import '../../core/bank_repository.dart';
import '../../widgets/painters.dart';
import 'exam_view_screen.dart';

/// صفحهٔ ۹ (دسکتاپ): شروع R8Force — انتخاب پایه/رشته و نوع سوالات.
/// در حالت اجرای دسکتاپ (ویندوز/لینوکس/مک)، این صفحه در اندازهٔ کامل
/// پنجرهٔ PC رندر می‌شود، نه در یک قاب موبایل کوچک.
class DesktopStartScreen extends StatefulWidget {
  const DesktopStartScreen({super.key});

  @override
  State<DesktopStartScreen> createState() => _DesktopStartScreenState();
}

class _DesktopStartScreenState extends State<DesktopStartScreen> {
  final repo = BankRepository.instance;
  List<String> grades = [];
  String? selectedStem;
  String questionType = 'همهٔ سوالات (تستی + تشریحی)';
  bool selectedElementary = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final list = await repo.listGradeFiles();
    setState(() {
      grades = list;
      selectedStem = list.first;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CircuitBackground(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const R8Logo(size: 84),
                  const SizedBox(height: 18),
                  const Text(
                    'سامانهٔ هوشمند آموزشی آر۸',
                    style: TextStyle(color: Color(0xFFC9A227), fontWeight: FontWeight.w900, fontSize: 28),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 28),
                  const Text('پایه یا رشته و نوع سوالات را انتخاب کنید:',
                      style: TextStyle(color: Colors.white70, fontSize: 14)),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(child: _dropdown('نوع سوالات', questionType, const [
                        'همهٔ سوالات (تستی + تشریحی)',
                        'فقط تستی',
                        'فقط تشریحی',
                      ], (v) => setState(() => questionType = v!))),
                      const SizedBox(width: 14),
                      Expanded(
                        child: grades.isEmpty
                            ? const SizedBox()
                            : _dropdown('پایه', selectedStem!, grades, (v) => setState(() => selectedStem = v)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 26),
                  Row(
                    children: [
                      Expanded(
                        child: _modeCard(
                          selected: selectedElementary,
                          emoji: '🦊',
                          title: 'دبستان (پایه اول تا ششم)',
                          subtitle: 'بازی، تمرین و بسته‌های یادگیری',
                          color: const Color(0xFFC9A227),
                          onTap: () => setState(() => selectedElementary = true),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: _modeCard(
                          selected: !selectedElementary,
                          emoji: '🧪',
                          title: 'دبیرستان و کنکور',
                          subtitle: 'شبیه‌ساز پاسخ‌برگ، کارنامه و بانک تست کنکوری',
                          color: const Color(0xFF2E7BD6),
                          onTap: () => setState(() => selectedElementary = false),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 26),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFC9A227),
                        foregroundColor: const Color(0xFF0A1420),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      onPressed: selectedStem == null
                          ? null
                          : () => Navigator.of(context).push(MaterialPageRoute(
                                builder: (_) => DesktopExamViewScreen(gradeStem: selectedStem!),
                              )),
                      child: const Text('شروع تمرین و آزمون ←', style: TextStyle(fontWeight: FontWeight.w800)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _dropdown(String label, String value, List<String> items, ValueChanged<String?> onChanged) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFF5FD0C4).withOpacity(0.4)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: items.contains(value) ? value : items.first,
          isExpanded: true,
          dropdownColor: const Color(0xFF122033),
          style: const TextStyle(color: Colors.white),
          icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.white70),
          items: items.map((g) => DropdownMenuItem(value: g, child: Text(g, overflow: TextOverflow.ellipsis))).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _modeCard({
    required bool selected,
    required String emoji,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: const Color(0xFF122033),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: selected ? color : Colors.white12, width: selected ? 2 : 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 26)),
            const SizedBox(height: 10),
            Text(title, style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 15)),
            const SizedBox(height: 4),
            Text(subtitle, style: const TextStyle(color: Colors.white70, fontSize: 11)),
          ],
        ),
      ),
    );
  }
}
