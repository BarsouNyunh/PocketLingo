import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocketlingo/main.dart';
import 'package:pocketlingo/models/question_model.dart';
import 'package:pocketlingo/providers/quiz_provider.dart';
import 'package:pocketlingo/services/data_repository.dart';
import 'package:pocketlingo/services/progress_service.dart';
import 'package:pocketlingo/widgets/drag_drop_sentence_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('PocketLingo smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: PocketLingoApp()));
    expect(find.byType(MaterialApp), findsOneWidget);
  });

  test('DataRepository targets Vercel Notion API endpoints', () {
    expect(
      DataRepository.remoteDatabaseUrl,
      'https://pocketlingo-notion-api.vercel.app/data/database.json',
    );
    expect(
      DataRepository.remoteManifestUrl,
      'https://pocketlingo-notion-api.vercel.app/manifest.json',
    );
  });

  test('Lesson.fromJson parses rules, examples, and pitfalls', () {
    final lesson = Lesson.fromJson({
      'id': 'conj_1er_groupe',
      'title': 'Verbes du 1er groupe',
      'categoryId': 'conjugaison',
      'subcategoryId': 'conj_1er_groupe',
      'level': 'B1–B2',
      'duration': '3 min',
      'objective': 'Maîtriser le présent et le subjonctif.',
      'rules': ['Règle 1', 'Règle 2'],
      'examples': ['Nous parlons.'],
      'pitfalls': ['Ne pas oublier la cédille.'],
      'order': 1,
    });

    expect(lesson.id, 'conj_1er_groupe');
    expect(lesson.rules, ['Règle 1', 'Règle 2']);
    expect(lesson.examples, ['Nous parlons.']);
    expect(lesson.pitfalls, ['Ne pas oublier la cédille.']);
  });

  test('Learning session resumes at exact index and resets when requested',
      () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    const cat = Category(
      id: 'conjugaison',
      title: 'Conjugaison',
      description: 'Desc',
      icon: 'history_edu',
      color: '0xFFEC4899',
    );
    const sub = SubCategory(
      id: 'conj_1er_groupe',
      title: '1er groupe',
      description: 'Desc',
      icon: 'text_fields',
    );
    final questions = [
      for (int i = 1; i <= 3; i++)
        Question(
          id: 'q_$i',
          categoryId: 'conjugaison',
          subcategoryId: 'conj_1er_groupe',
          type: QuestionType.qcm,
          level: 'B1',
          textSnippet: '',
          prompt: 'Q$i',
          options: const ['A', 'B', 'C', 'D'],
          correctAnswerIndex: 0,
          explanation: 'Exp $i',
        ),
    ];

    final sessionNotifier = container.read(quizSessionProvider.notifier);
    sessionNotifier.startLearningSession(
      cat,
      subcategory: sub,
      allQuestions: questions,
    );
    final firstOrder =
        container.read(quizSessionProvider).questions.map((q) => q.id).toList();

    // Answer question 0 correctly -> saved resumeIndex becomes 1
    sessionNotifier.selectOption(0);
    sessionNotifier.checkAnswer();
    await Future<void>.delayed(Duration.zero);

    final scopeKey = ProgressService.scopeKeyFor(
      cat.id,
      subcategoryId: sub.id,
    );
    expect(container.read(progressProvider)[scopeKey]?.currentIndex, 1);

    // Re-open same topic -> must resume at exact index 1 with same order
    sessionNotifier.startLearningSession(
      cat,
      subcategory: sub,
      allQuestions: questions,
    );
    final resumed = container.read(quizSessionProvider);
    expect(resumed.currentIndex, 1);
    expect(resumed.questions.map((q) => q.id).toList(), firstOrder);
    expect(resumed.score, 1);

    // Force reset -> goes back to index 0 with score 0
    sessionNotifier.startLearningSession(
      cat,
      subcategory: sub,
      allQuestions: questions,
      forceReset: true,
    );
    final resetState = container.read(quizSessionProvider);
    expect(resetState.currentIndex, 0);
    expect(resetState.score, 0);
  });

  testWidgets('DragDropSentenceWidget handles duplicate words independently', (
    WidgetTester tester,
  ) async {
    const q = Question(
      id: 'test_dup_1',
      categoryId: 'grammaire_lexique',
      subcategoryId: 'gl_connecteurs',
      type: QuestionType.dragDrop,
      level: 'B2',
      textSnippet: '',
      prompt: 'Reconstituez :',
      options: [],
      correctAnswerIndex: 0,
      words: ['de', 'plus', 'de', 'temps'],
      correctSentence: 'de plus de temps',
      explanation: 'Test',
    );

    List<String> latest = const [];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DragDropSentenceWidget(
            question: q,
            currentWords: latest,
            isSubmitted: false,
            onWordsChanged: (w) => latest = w,
          ),
        ),
      ),
    );

    final deTiles = find.text('de');
    expect(deTiles, findsNWidgets(2));
    await tester.tap(deTiles.first);
    await tester.pump();
    await tester.tap(find.text('de').last);
    await tester.pump();

    expect(latest, ['de', 'de']);
  });

  test('DataRepository.loadData parses bundled database.json cleanly', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final res = await DataRepository().loadData();
    expect(res.categories.length, 4);
    expect(res.lessons.length, 16);
    expect(res.questions.length, 560);
    expect(res.source, 'asset');
  });
}
