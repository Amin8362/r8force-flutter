import 'dart:convert';
import 'dart:math';

import 'package:flutter/services.dart' show rootBundle;
import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';

/// معادل app/core/data_loader.py (BankRepository) در نسخهٔ پایتون:
/// فایل‌های JSON بانک سوالات واقعی را از assets/bank_q/ می‌خواند، پکیج‌های
/// ۱۰×۱۰۰ می‌سازد و وضعیت دانلود/پیشرفت بازی را با shared_preferences
/// ماندگار نگه می‌دارد.
class BankRepository {
  BankRepository._internal();
  static final BankRepository instance = BankRepository._internal();

  static const int questionsPerPackage = 100;
  static const int totalStages = 20;
  static const int questionsPerStage = 10;

  final Map<String, GradeBank> _cache = {};
  final Map<String, List<QuestionPackage>> _packagesCache = {};
  SharedPreferences? _prefs;

  Future<SharedPreferences> get _prefsInstance async =>
      _prefs ??= await SharedPreferences.getInstance();

  /// فهرست فایل‌های بانک سوالات. چون assets را در زمان اجرا نمی‌شود لیست کرد،
  /// نام فایل‌ها (که با pubspec.yaml هم‌خوان هستند) این‌جا به‌صورت صریح آمده؛
  /// اگر بانک سوالات را عوض کردید، همین لیست را هم به‌روز کنید.
  static const List<String> gradeStems = [
    'grade-01', 'grade-02', 'grade-03', 'grade-04', 'grade-05', 'grade-06',
    'grade-07', 'grade-08', 'grade-09',
    'grade-10-ensani', 'grade-10-riazi-tajrobi',
    'grade-11-ensani', 'grade-11-riazi', 'grade-11-tajrobi',
    'grade-12-ensani', 'grade-12-riazi', 'grade-12-tajrobi',
  ];

  Future<List<String>> listGradeFiles() async => gradeStems;

  bool isElementary(String stem) {
    final m = RegExp(r'grade-(\d+)').firstMatch(stem);
    final n = m != null ? int.parse(m.group(1)!) : 0;
    return n >= 1 && n <= 6;
  }

  bool isHighSchool(String stem) {
    final m = RegExp(r'grade-(\d+)').firstMatch(stem);
    final n = m != null ? int.parse(m.group(1)!) : 0;
    return n >= 10;
  }

  /// برچسب فارسی‌خوان برای یک stem مثل grade-07 یا grade-11-tajrobi.
  String gradeLabel(String stem, {GradeBank? bank}) {
    if (bank != null && bank.bookTitle.isNotEmpty) {
      final branch = bank.branch.isNotEmpty ? ' (${bank.branch})' : '';
      return '${bank.bookTitle}$branch';
    }
    final numMatch = RegExp(r'grade-(\d+)').firstMatch(stem);
    final n = numMatch != null ? int.parse(numMatch.group(1)!) : 0;
    const words = [
      '', 'اول', 'دوم', 'سوم', 'چهارم', 'پنجم', 'ششم',
      'هفتم', 'هشتم', 'نهم', 'دهم', 'یازدهم', 'دوازدهم',
    ];
    final label = n > 0 && n < words.length ? words[n] : stem;
    final isHigh = n >= 10;
    return isHigh ? 'پایه $label دبیرستان' : 'پایه $label ابتدایی/متوسطه';
  }

  Future<GradeBank> loadGrade(String stem) async {
    final cached = _cache[stem];
    if (cached != null) return cached;
    final raw = await rootBundle.loadString('assets/bank_q/$stem.json');
    final bank = GradeBank.fromJson(stem, json.decode(raw) as Map<String, dynamic>);
    _cache[stem] = bank;
    return bank;
  }

  /// ساخت پکیج‌های ۱۰۰تایی به‌صورت round-robin بین فصل‌ها، با shuffle
  /// قطعی (seed شده با نام فایل) تا هیچ سوالی بین پکیج‌ها تکرار نشود.
  Future<List<QuestionPackage>> packagesFor(String stem) async {
    final cachedPkgs = _packagesCache[stem];
    if (cachedPkgs != null) return cachedPkgs;

    final bank = await loadGrade(stem);
    final byChapter = <List<Object>>[];
    for (final c in bank.chapters) {
      final items = <Object>[...c.mcq, ...c.problems];
      final rnd = Random(stem.hashCode ^ c.chapterNumber);
      items.shuffle(rnd);
      byChapter.add(items);
    }

    final ordered = <Object>[];
    var remaining = byChapter.map((l) => List<Object>.from(l)).toList();
    while (remaining.any((l) => l.isNotEmpty)) {
      for (final l in remaining) {
        if (l.isNotEmpty) ordered.add(l.removeAt(0));
      }
    }

    final packages = <QuestionPackage>[];
    var idx = 1;
    for (var i = 0; i < ordered.length; i += questionsPerPackage) {
      final chunk = ordered.skip(i).take(questionsPerPackage).toList();
      final ids = chunk
          .map((q) => q is McqQuestion ? q.id : (q as ProblemQuestion).id)
          .toList();
      packages.add(QuestionPackage(
        gradeStem: stem,
        index: idx,
        questionIds: ids,
        downloaded: idx == 1, // اولین پکیج همیشه از ابتدا در دسترس است
      ));
      idx++;
    }

    final state = await _loadDownloadState();
    final downloadedSet = (state[stem] as List?)?.cast<int>() ?? [1];
    for (final p in packages) {
      if (downloadedSet.contains(p.index)) p.downloaded = true;
    }

    _packagesCache[stem] = packages;
    return packages;
  }

  Future<Map<String, dynamic>> _loadDownloadState() async {
    final prefs = await _prefsInstance;
    final raw = prefs.getString('download_state');
    if (raw == null) return {};
    return json.decode(raw) as Map<String, dynamic>;
  }

  Future<void> setPackageDownloaded(String stem, int index) async {
    final packages = await packagesFor(stem);
    final pkg = packages.firstWhere((p) => p.index == index);
    pkg.downloaded = true;

    final prefs = await _prefsInstance;
    final state = await _loadDownloadState();
    final current = ((state[stem] as List?)?.cast<int>() ?? [1]).toSet();
    current.add(index);
    state[stem] = current.toList()..sort();
    await prefs.setString('download_state', json.encode(state));
  }

  /// همهٔ سوالات پکیج‌های دانلودشده (برای استفاده در حالت سرعتی و آزمون).
  Future<List<Object>> downloadedQuestions(String stem) async {
    final bank = await loadGrade(stem);
    final byId = <String, Object>{
      for (final q in bank.allMcq) q.id: q,
      for (final q in bank.allProblems) q.id: q,
    };
    final packages = await packagesFor(stem);
    final result = <Object>[];
    for (final p in packages.where((p) => p.downloaded)) {
      for (final id in p.questionIds) {
        final q = byId[id];
        if (q != null) result.add(q);
      }
    }
    return result;
  }

  // ---------------------------------------------------------------------
  // پیشرفت بازی مرحله‌ای
  // ---------------------------------------------------------------------

  Future<GameProgress> gameProgress(String stem) async {
    final prefs = await _prefsInstance;
    final raw = prefs.getString('game_progress_$stem');
    if (raw == null) return GameProgress(gradeStem: stem);
    return GameProgress.fromJson(stem, json.decode(raw) as Map<String, dynamic>);
  }

  Future<void> completeStage(String stem, int stage, int stars) async {
    final progress = await gameProgress(stem);
    progress.starsByStage[stage] =
        max(progress.starsByStage[stage] ?? 0, stars);
    if (stage >= progress.currentStage && stage < totalStages) {
      progress.currentStage = stage + 1;
    }
    final prefs = await _prefsInstance;
    await prefs.setString('game_progress_$stem', json.encode(progress.toJson()));
  }

  /// انتخاب قطعی ۱۰ سوال برای یک مرحله، با سختی افزایش‌یابنده از آسان به سخت.
  Future<List<Object>> stageQuestions(String stem, int stage,
      {int perStage = questionsPerStage}) async {
    final bank = await loadGrade(stem);
    final all = bank.allQuestions;
    if (all.isEmpty) return [];

    const order = {'easy': 0, 'medium': 1, 'hard': 2};
    final sorted = List<Object>.from(all)
      ..sort((a, b) {
        final da = a is McqQuestion ? a.difficulty : (a as ProblemQuestion).difficulty;
        final db = b is McqQuestion ? b.difficulty : (b as ProblemQuestion).difficulty;
        return (order[da] ?? 1).compareTo(order[db] ?? 1);
      });

    // بر اساس شمارهٔ مرحله، یک پنجره رو به جلو در لیست مرتب‌شده باز می‌کنیم
    // تا مراحل اولیه آسان‌تر و مراحل آخر سخت‌تر باشند.
    final bucketSize = max(1, (sorted.length / totalStages).ceil());
    final start = min(((stage - 1) * bucketSize * 0.6).round(), max(0, sorted.length - perStage));
    final rnd = Random(stem.hashCode ^ stage);
    final windowEnd = min(sorted.length, start + bucketSize * 3);
    final windowList = sorted.sublist(start, windowEnd);
    windowList.shuffle(rnd);
    final picked = windowList.take(perStage).toList();
    if (picked.length < perStage) {
      final extra = sorted.where((q) => !picked.contains(q)).take(perStage - picked.length);
      picked.addAll(extra);
    }
    return picked;
  }
}
