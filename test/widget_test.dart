import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocketlingo/main.dart';
import 'package:pocketlingo/models/question_model.dart';
import 'package:pocketlingo/services/data_repository.dart';
import 'package:pocketlingo/widgets/drag_drop_sentence_widget.dart';

void main() {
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

    // Tap both occurrences of "de" separately
    final deTiles = find.text('de');
    expect(deTiles, findsNWidgets(2));
    await tester.tap(deTiles.first);
    await tester.pump();
    await tester.tap(find.text('de').last);
    await tester.pump();

    expect(latest, ['de', 'de']);
  });
}
