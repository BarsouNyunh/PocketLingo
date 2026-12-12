import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/question_model.dart';
import '../services/data_repository.dart';

// Database State
class DatabaseState {
  final List<Category> categories;
  final List<Question> questions;
  final bool isLoading;
  final bool isSyncing;
  final String source; // "cache", "remote", "asset"
  final String? error;

  const DatabaseState({
    this.categories = const [],
    this.questions = const [],
    this.isLoading = true,
    this.isSyncing = false,
    this.source = 'asset',
    this.error,
  });

  DatabaseState copyWith({
    List<Category>? categories,
    List<Question>? questions,
    bool? isLoading,
    bool? isSyncing,
    String? source,
    String? error,
  }) {
    return DatabaseState(
      categories: categories ?? this.categories,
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

      // 1. Instant load from local cache or APK asset fallback
      final initialData = await _repository.loadData();
      state = state.copyWith(
        categories: initialData.categories,
        questions: initialData.questions,
        source: initialData.source,
        isLoading: false,
      );

      // 2. Background sync with remote Firebase Hosting CDN
      state = state.copyWith(isSyncing: true);
      final remoteData = await _repository.syncRemoteData();
      if (remoteData != null) {
        state = state.copyWith(
          categories: remoteData.categories,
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
        error: 'Erreur de chargement des données: $e',
      );
    }
  }

  Future<void> refreshRemoteData() async {
    state = state.copyWith(isSyncing: true);
    final remoteData = await _repository.syncRemoteData();
    if (remoteData != null) {
      state = state.copyWith(
        categories: remoteData.categories,
        questions: remoteData.questions,
        source: 'remote',
        isSyncing: false,
      );
    } else {
      state = state.copyWith(isSyncing: false);
    }
  }
}

final databaseProvider =
    StateNotifierProvider<DatabaseNotifier, DatabaseState>((ref) {
  return DatabaseNotifier();
});

// Quiz Mode Enum
enum QuizMode { learning, exam }

// Quiz Session State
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
    this.timeRemainingSeconds = 1800, // 30 minutes for TEF IRN exam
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
  Timer? _examTimer;

  QuizSessionNotifier()
      : super(const QuizSessionState(mode: QuizMode.learning));

  void startLearningSession(
    Category category, {
    SubCategory? subcategory,
    required List<Question> allQuestions,
  }) {
    List<Question> filteredQuestions;
    if (subcategory != null) {
      filteredQuestions = allQuestions
          .where((q) =>
              q.categoryId == category.id && q.subcategoryId == subcategory.id)
          .toList();
    } else {
      filteredQuestions =
          allQuestions.where((q) => q.categoryId == category.id).toList();
    }

    filteredQuestions.shuffle(); // Randomize questions order every session

    _examTimer?.cancel();
    state = QuizSessionState(
      mode: QuizMode.learning,
      category: category,
      subcategory: subcategory,
      questions: filteredQuestions,
      currentIndex: 0,
      currentDragWords: const [],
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
      timeRemainingSeconds: 1800, // 30 minutes
      isExamPaused: false,
      currentDragWords: const [],
    );

    _examTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (state.isExamPaused) return; // Do not decrement when paused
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
      correct = (assembledSentence.trim() ==
          question.correctSentence?.trim());
    }

    final newResults = Map<int, bool>.from(state.userResults);
    newResults[state.currentIndex] = correct;

    state = state.copyWith(
      isAnswerSubmitted: true,
      isCorrect: correct,
      userResults: newResults,
    );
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
  return QuizSessionNotifier();
});
