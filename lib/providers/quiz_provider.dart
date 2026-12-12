import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/question_model.dart';
import '../services/data_repository.dart';
import '../services/progress_service.dart';

// Database State
class DatabaseState {
  final List<Category> categories;
  final List<Lesson> lessons;
  final List<Question> questions;
  final bool isLoading;
  final bool isSyncing;
  final String source; // "cache", "remote", "asset"
  final String? error;

  const DatabaseState({
    this.categories = const [],
    this.lessons = const [],
    this.questions = const [],
    this.isLoading = true,
    this.isSyncing = false,
    this.source = 'asset',
    this.error,
  });

  DatabaseState copyWith({
    List<Category>? categories,
    List<Lesson>? lessons,
    List<Question>? questions,
    bool? isLoading,
    bool? isSyncing,
    String? source,
    String? error,
  }) {
    return DatabaseState(
      categories: categories ?? this.categories,
      lessons: lessons ?? this.lessons,
      questions: questions ?? this.questions,
      isLoading: isLoading ?? this.isLoading,
      isSyncing: isSyncing ?? this.isSyncing,
      source: source ?? this.source,
      error: error,
    );
  }
}

class DatabaseNotifier extends StateNotifier<DatabaseState> {
  final DataRepository _repository = DataRepository();

  DatabaseNotifier() : super(const DatabaseState()) {
    loadDatabase();
  }

  Future<void> loadDatabase() async {
    try {
      state = state.copyWith(isLoading: true);

      // 1. Instant load from cache or bundled asset
      final initialData = await _repository.loadData();
      state = state.copyWith(
        categories: initialData.categories,
        lessons: initialData.lessons,
        questions: initialData.questions,
        source: initialData.source,
        isLoading: false,
      );

      // 2. Background sync with Notion + Vercel API
      state = state.copyWith(isSyncing: true);
      final remoteData = await _repository.syncRemoteData();
      if (remoteData != null) {
        state = state.copyWith(
          categories: remoteData.categories,
          lessons: remoteData.lessons,
          questions: remoteData.questions,
          source: 'remote',
          isSyncing: false,
        );
      } else {
        state = state.copyWith(isSyncing: false);
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        isSyncing: false,
        error: 'Өгөгдөл ачаалахад алдаа гарлаа: $e',
      );
    }
  }

  Future<bool> refreshRemoteData() async {
    state = state.copyWith(isSyncing: true);
    final remoteData = await _repository.syncRemoteData();
    if (remoteData != null) {
      state = state.copyWith(
        categories: remoteData.categories,
        lessons: remoteData.lessons,
        questions: remoteData.questions,
        source: 'remote',
        isSyncing: false,
      );
      return true;
    } else {
      state = state.copyWith(isSyncing: false);
      return false;
    }
  }
}

final databaseProvider =
    StateNotifierProvider<DatabaseNotifier, DatabaseState>((ref) {
  return DatabaseNotifier();
});

class ProgressNotifier extends StateNotifier<Map<String, TopicProgress>> {
  final ProgressService _service = ProgressService();

  ProgressNotifier() : super(const {}) {
    _load();
  }

  Future<void> _load() async {
    state = await _service.loadAll();
  }

  Future<void> saveProgress(String scopeKey, TopicProgress progress) async {
    state = {...state, scopeKey: progress};
    await _service.save(scopeKey, progress);
  }

  Future<void> resetProgress(String scopeKey) async {
    final next = Map<String, TopicProgress>.from(state);
    next.remove(scopeKey);
    state = next;
    await _service.clear(scopeKey);
  }
}

final progressProvider =
    StateNotifierProvider<ProgressNotifier, Map<String, TopicProgress>>((ref) {
  return ProgressNotifier();
});

enum QuizMode { learning, exam }

class QuizSessionState {
  final QuizMode mode;
  final Category? category;
  final SubCategory? subcategory;
  final List<Question> questions;
  final int currentIndex;
  final int? selectedOptionIndex;
  final List<String> currentDragWords;
  final String? typedAnswer;
  final bool isAnswerSubmitted;
  final bool isCorrect;
  final Map<int, bool> userResults; // index -> isCorrect
  final int timeRemainingSeconds;
  final bool isExamFinished;
  final bool isExamPaused;

  const QuizSessionState({
    required this.mode,
    this.category,
    this.subcategory,
    this.questions = const [],
    this.currentIndex = 0,
    this.selectedOptionIndex,
    this.currentDragWords = const [],
    this.typedAnswer,
    this.isAnswerSubmitted = false,
    this.isCorrect = false,
    this.userResults = const {},
    this.timeRemainingSeconds = 1800,
    this.isExamFinished = false,
    this.isExamPaused = false,
  });

  Question? get currentQuestion =>
      questions.isNotEmpty && currentIndex < questions.length
          ? questions[currentIndex]
          : null;

  int get score => userResults.values.where((v) => v).length;

  bool get isCurrentAnswerSelected {
    final q = currentQuestion;
    if (q == null) return false;
    if (q.type == QuestionType.qcm || q.type == QuestionType.trous) {
      return selectedOptionIndex != null;
    } else if (q.type == QuestionType.dragDrop) {
      return currentDragWords.isNotEmpty;
    }
    return false;
  }

  QuizSessionState copyWith({
    QuizMode? mode,
    Category? category,
    SubCategory? subcategory,
    List<Question>? questions,
    int? currentIndex,
    int? selectedOptionIndex,
    List<String>? currentDragWords,
    String? typedAnswer,
    bool? isAnswerSubmitted,
    bool? isCorrect,
    Map<int, bool>? userResults,
    int? timeRemainingSeconds,
    bool? isExamFinished,
    bool? isExamPaused,
  }) {
    return QuizSessionState(
      mode: mode ?? this.mode,
      category: category ?? this.category,
      subcategory: subcategory ?? this.subcategory,
      questions: questions ?? this.questions,
      currentIndex: currentIndex ?? this.currentIndex,
      selectedOptionIndex: selectedOptionIndex ?? this.selectedOptionIndex,
      currentDragWords: currentDragWords ?? this.currentDragWords,
      typedAnswer: typedAnswer ?? this.typedAnswer,
      isAnswerSubmitted: isAnswerSubmitted ?? this.isAnswerSubmitted,
      isCorrect: isCorrect ?? this.isCorrect,
      userResults: userResults ?? this.userResults,
      timeRemainingSeconds:
          timeRemainingSeconds ?? this.timeRemainingSeconds,
      isExamFinished: isExamFinished ?? this.isExamFinished,
      isExamPaused: isExamPaused ?? this.isExamPaused,
    );
  }
}

class QuizSessionNotifier extends StateNotifier<QuizSessionState> {
  final Ref _ref;
  Timer? _examTimer;

  QuizSessionNotifier(this._ref)
      : super(const QuizSessionState(mode: QuizMode.learning));

  void startLearningSession(
    Category category, {
    SubCategory? subcategory,
    required List<Question> allQuestions,
    bool forceReset = false,
  }) {
    final List<Question> pool = subcategory != null
        ? allQuestions
            .where((q) =>
                q.categoryId == category.id &&
                q.subcategoryId == subcategory.id)
            .toList()
        : allQuestions.where((q) => q.categoryId == category.id).toList();

    final String scopeKey = ProgressService.scopeKeyFor(
      category.id,
      subcategoryId: subcategory?.id,
    );
    final progressNotifier = _ref.read(progressProvider.notifier);
    final savedMap = _ref.read(progressProvider);
    final TopicProgress? saved = forceReset ? null : savedMap[scopeKey];

    List<Question> orderedQuestions;
    int startIndex = 0;
    Map<int, bool> restoredResults = {};

    if (saved != null && !saved.isCompleted && pool.isNotEmpty) {
      final byId = {for (final q in pool) q.id: q};
      final List<Question> rebuilt = [];
      final Set<String> seenIds = {};
      for (final id in saved.orderIds) {
        final match = byId[id];
        if (match != null) {
          rebuilt.add(match);
          seenIds.add(id);
        }
      }
      // Append any newly added Notion questions so new content appears without losing position
      final newOnes = pool.where((q) => !seenIds.contains(q.id)).toList()
        ..shuffle();
      rebuilt.addAll(newOnes);

      orderedQuestions = rebuilt;
      startIndex = saved.currentIndex.clamp(0, orderedQuestions.length - 1);
      for (int i = 0; i < orderedQuestions.length; i++) {
        final ans = saved.answers[orderedQuestions[i].id];
        if (ans != null) {
          restoredResults[i] = ans;
        }
      }
    } else {
      orderedQuestions = List<Question>.from(pool)..shuffle();
      if (forceReset) {
        progressNotifier.resetProgress(scopeKey);
      }
      if (orderedQuestions.isNotEmpty) {
        progressNotifier.saveProgress(
          scopeKey,
          TopicProgress(
            orderIds: orderedQuestions.map((q) => q.id).toList(),
            currentIndex: 0,
            answers: const {},
            isCompleted: false,
          ),
        );
      }
    }

    _examTimer?.cancel();
    state = QuizSessionState(
      mode: QuizMode.learning,
      category: category,
      subcategory: subcategory,
      questions: orderedQuestions,
      currentIndex: startIndex,
      userResults: restoredResults,
      currentDragWords: const [],
    );
  }

  void restartCurrentLearningSession() {
    final category = state.category;
    if (category == null) return;
    final allQuestions = _ref.read(databaseProvider).questions;
    startLearningSession(
      category,
      subcategory: state.subcategory,
      allQuestions: allQuestions,
      forceReset: true,
    );
  }

  void startExamSession(List<Question> allQuestions) {
    final shuffledQuestions = List<Question>.from(allQuestions)..shuffle();
    final examQuestions = shuffledQuestions.take(40).toList();
    _examTimer?.cancel();

    state = QuizSessionState(
      mode: QuizMode.exam,
      category: null,
      subcategory: null,
      questions: examQuestions,
      currentIndex: 0,
      timeRemainingSeconds: 1800,
      isExamPaused: false,
      currentDragWords: const [],
    );

    _examTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (state.isExamPaused) return;
      if (state.timeRemainingSeconds <= 1) {
        timer.cancel();
        finishExam();
      } else {
        state = state.copyWith(
            timeRemainingSeconds: state.timeRemainingSeconds - 1);
      }
    });
  }

  void togglePauseExam() {
    state = state.copyWith(isExamPaused: !state.isExamPaused);
  }

  void pauseExam() {
    state = state.copyWith(isExamPaused: true);
  }

  void resumeExam() {
    state = state.copyWith(isExamPaused: false);
  }

  void selectOption(int index) {
    if (state.isAnswerSubmitted && state.mode == QuizMode.learning) return;
    state = state.copyWith(selectedOptionIndex: index);
  }

  void updateDragWords(List<String> words) {
    if (state.isAnswerSubmitted && state.mode == QuizMode.learning) return;
    state = state.copyWith(currentDragWords: words);
  }

  void checkAnswer() {
    final question = state.currentQuestion;
    if (question == null) return;

    bool correct = false;

    if (question.type == QuestionType.qcm ||
        question.type == QuestionType.trous) {
      if (state.selectedOptionIndex != null) {
        correct = (state.selectedOptionIndex == question.correctAnswerIndex);
      }
    } else if (question.type == QuestionType.dragDrop) {
      final assembledSentence = state.currentDragWords.join(' ');
      correct =
          (assembledSentence.trim() == question.correctSentence?.trim());
    }

    final newResults = Map<int, bool>.from(state.userResults);
    newResults[state.currentIndex] = correct;

    state = state.copyWith(
      isAnswerSubmitted: true,
      isCorrect: correct,
      userResults: newResults,
    );

    if (state.mode == QuizMode.learning && state.category != null) {
      final String scopeKey = ProgressService.scopeKeyFor(
        state.category!.id,
        subcategoryId: state.subcategory?.id,
      );
      final Map<String, bool> answersById = {};
      for (final entry in newResults.entries) {
        if (entry.key >= 0 && entry.key < state.questions.length) {
          answersById[state.questions[entry.key].id] = entry.value;
        }
      }
      final bool isLast = state.currentIndex >= state.questions.length - 1;
      final int resumeIndex = isLast
          ? state.questions.length - 1
          : state.currentIndex + 1;

      _ref.read(progressProvider.notifier).saveProgress(
            scopeKey,
            TopicProgress(
              orderIds: state.questions.map((q) => q.id).toList(),
              currentIndex: resumeIndex,
              answers: answersById,
              isCompleted: isLast,
            ),
          );
    }
  }

  void nextQuestion() {
    if (state.currentIndex + 1 < state.questions.length) {
      final nextIdx = state.currentIndex + 1;

      state = QuizSessionState(
        mode: state.mode,
        category: state.category,
        subcategory: state.subcategory,
        questions: state.questions,
        currentIndex: nextIdx,
        selectedOptionIndex: null,
        isAnswerSubmitted: false,
        isCorrect: false,
        userResults: state.userResults,
        timeRemainingSeconds: state.timeRemainingSeconds,
        isExamFinished: state.isExamFinished,
        isExamPaused: state.isExamPaused,
        currentDragWords: const [],
      );
    } else {
      if (state.mode == QuizMode.exam) {
        finishExam();
      }
    }
  }

  void finishExam() {
    _examTimer?.cancel();
    state = state.copyWith(isExamFinished: true);
  }

  @override
  void dispose() {
    _examTimer?.cancel();
    super.dispose();
  }
}

final quizSessionProvider =
    StateNotifierProvider<QuizSessionNotifier, QuizSessionState>((ref) {
  return QuizSessionNotifier(ref);
});
