/// مدل‌های دادهٔ بانک سوالات — معادل app/core/models.py در نسخهٔ پایتون.
/// بدون هیچ وابستگی به Flutter/UI.

class McqQuestion {
  final String id;
  final String question;
  final List<String> options;
  final int correctIndex;
  final String? hint;
  final String difficulty; // easy | medium | hard
  final int chapterNumber;
  final String chapterTitle;

  McqQuestion({
    required this.id,
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.chapterNumber,
    required this.chapterTitle,
    this.hint,
    this.difficulty = 'medium',
  });

  factory McqQuestion.fromJson(
    Map<String, dynamic> json,
    int chapterNumber,
    String chapterTitle,
  ) {
    return McqQuestion(
      id: json['id']?.toString() ?? '',
      question: json['question']?.toString() ?? '',
      options: (json['options'] as List?)?.map((e) => e.toString()).toList() ??
          const [],
      correctIndex: (json['correct_index'] as num?)?.toInt() ?? 0,
      hint: json['hint']?.toString(),
      difficulty: json['difficulty']?.toString() ?? 'medium',
      chapterNumber: chapterNumber,
      chapterTitle: chapterTitle,
    );
  }
}

class ProblemQuestion {
  final String id;
  final String question;
  final String solution;
  final String? hint;
  final String difficulty;
  final int chapterNumber;
  final String chapterTitle;

  ProblemQuestion({
    required this.id,
    required this.question,
    required this.solution,
    required this.chapterNumber,
    required this.chapterTitle,
    this.hint,
    this.difficulty = 'medium',
  });

  factory ProblemQuestion.fromJson(
    Map<String, dynamic> json,
    int chapterNumber,
    String chapterTitle,
  ) {
    return ProblemQuestion(
      id: json['id']?.toString() ?? '',
      question: json['question']?.toString() ?? '',
      solution: json['solution']?.toString() ?? json['answer']?.toString() ?? '',
      hint: json['hint']?.toString(),
      difficulty: json['difficulty']?.toString() ?? 'medium',
      chapterNumber: chapterNumber,
      chapterTitle: chapterTitle,
    );
  }
}

class Chapter {
  final int chapterNumber;
  final String chapterTitle;
  final List<McqQuestion> mcq;
  final List<ProblemQuestion> problems;

  Chapter({
    required this.chapterNumber,
    required this.chapterTitle,
    required this.mcq,
    required this.problems,
  });

  factory Chapter.fromJson(Map<String, dynamic> json) {
    final num_ = (json['chapter_number'] as num?)?.toInt() ?? 0;
    final title = json['chapter_title']?.toString() ?? 'فصل $num_';
    return Chapter(
      chapterNumber: num_,
      chapterTitle: title,
      mcq: ((json['mcq'] as List?) ?? const [])
          .map((e) => McqQuestion.fromJson(e as Map<String, dynamic>, num_, title))
          .toList(),
      problems: ((json['problems'] as List?) ?? const [])
          .map((e) =>
              ProblemQuestion.fromJson(e as Map<String, dynamic>, num_, title))
          .toList(),
    );
  }
}

class GradeBank {
  final String fileStem;
  final String grade;
  final String branch;
  final String bookTitle;
  final List<Chapter> chapters;

  GradeBank({
    required this.fileStem,
    required this.grade,
    required this.branch,
    required this.bookTitle,
    required this.chapters,
  });

  factory GradeBank.fromJson(String fileStem, Map<String, dynamic> json) {
    return GradeBank(
      fileStem: fileStem,
      grade: json['grade']?.toString() ?? '',
      branch: json['branch']?.toString() ?? '',
      bookTitle: json['book_title']?.toString() ?? 'ریاضی',
      chapters: ((json['chapters'] as List?) ?? const [])
          .map((e) => Chapter.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  List<McqQuestion> get allMcq => chapters.expand((c) => c.mcq).toList();
  List<ProblemQuestion> get allProblems =>
      chapters.expand((c) => c.problems).toList();

  /// همهٔ سوالات (چندگزینه‌ای + تشریحی) با هم، برای ساخت پکیج‌ها.
  List<Object> get allQuestions => [...allMcq, ...allProblems];
}

class QuestionPackage {
  final String gradeStem;
  final int index; // 1..N
  final List<String> questionIds;
  bool downloaded;

  QuestionPackage({
    required this.gradeStem,
    required this.index,
    required this.questionIds,
    this.downloaded = false,
  });
}

/// وضعیت پیشرفت بازی مرحله‌ای برای یک پایه.
class GameProgress {
  final String gradeStem;
  int currentStage;
  int lives;
  final Map<int, int> starsByStage; // stage -> 0..3

  GameProgress({
    required this.gradeStem,
    this.currentStage = 1,
    this.lives = 3,
    Map<int, int>? starsByStage,
  }) : starsByStage = starsByStage ?? {};

  int get totalStars => starsByStage.values.fold(0, (a, b) => a + b);

  factory GameProgress.fromJson(String gradeStem, Map<String, dynamic> json) {
    final starsRaw = (json['stars'] as Map?) ?? {};
    return GameProgress(
      gradeStem: gradeStem,
      currentStage: (json['current_stage'] as num?)?.toInt() ?? 1,
      lives: (json['lives'] as num?)?.toInt() ?? 3,
      starsByStage: starsRaw.map(
        (k, v) => MapEntry(int.parse(k.toString()), (v as num).toInt()),
      ),
    );
  }

  Map<String, dynamic> toJson() => {
        'current_stage': currentStage,
        'lives': lives,
        'stars': starsByStage.map((k, v) => MapEntry(k.toString(), v)),
      };
}
