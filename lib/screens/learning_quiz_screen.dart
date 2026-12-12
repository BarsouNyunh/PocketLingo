import 'dart:math';
import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/question_model.dart';
import '../providers/quiz_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/drag_drop_sentence_widget.dart';
import '../widgets/fill_gap_widget.dart';
import '../widgets/formatted_text.dart';
import '../widgets/qcm_option_card.dart';
import '../widgets/quiz_bottom_feedback.dart';

class LearningQuizScreen extends ConsumerStatefulWidget {
  const LearningQuizScreen({super.key});

  @override
  ConsumerState<LearningQuizScreen> createState() =>
      _LearningQuizScreenState();
}

class _LearningQuizScreenState extends ConsumerState<LearningQuizScreen> {
  late ConfettiController _confettiController;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _confettiController =
        ConfettiController(duration: const Duration(milliseconds: 900));
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  String _formatTypeLabel(QuestionType type) {
    switch (type) {
      case QuestionType.qcm:
        return 'Сонгох (QCM)';
      case QuestionType.trous:
        return 'Нөхөх дасгал';
      case QuestionType.dragDrop:
        return 'Өгүүлбэр бүтээх';
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(quizSessionProvider);
    final notifier = ref.read(quizSessionProvider.notifier);
    final currentQ = session.currentQuestion;

    if (currentQ == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Дасгал')),
        body: const Center(
          child: Text('Энэ хэсэгт асуулт алга байна.'),
        ),
      );
    }

    final int total = session.questions.length;
    final double progress = (session.currentIndex + 1) / total;
    final bool isLast = session.currentIndex >= total - 1;
    final bool isB2 = currentQ.level == 'B2';

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.background,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          tooltip: 'Гарах',
          onPressed: () => Navigator.pop(context),
        ),
        titleSpacing: 0,
        title: Padding(
          padding: const EdgeInsets.only(right: 16),
          child: Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0, end: progress),
                    duration: const Duration(milliseconds: 280),
                    builder: (_, value, __) => LinearProgressIndicator(
                      value: value,
                      minHeight: 8,
                      backgroundColor: AppTheme.border,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        AppTheme.primary,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '${session.currentIndex + 1}/$total',
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textSecondary,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
      ),
      body: Stack(
        children: [
          Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  controller: _scrollController,
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 140),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 220),
                    child: Column(
                      key: ValueKey(currentQ.id),
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            PillBadge(
                              label: 'Түвшин ${currentQ.level}',
                              backgroundColor: isB2
                                  ? AppTheme.indigoSoft
                                  : AppTheme.successSoft,
                              textColor:
                                  isB2 ? AppTheme.indigo : AppTheme.success,
                            ),
                            const SizedBox(width: 8),
                            PillBadge(
                              label: _formatTypeLabel(currentQ.type),
                              backgroundColor: AppTheme.surfaceSubtle,
                              textColor: AppTheme.textSecondary,
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Reading excerpt card when applicable
                        if (currentQ.textSnippet.trim().isNotEmpty &&
                            currentQ.type != QuestionType.trous) ...[
                          Container(
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              color: AppTheme.surfaceTint,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: AppTheme.primary.withValues(alpha: 0.25),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Row(
                                  children: [
                                    Icon(
                                      Icons.menu_book_rounded,
                                      size: 16,
                                      color: AppTheme.primary,
                                    ),
                                    SizedBox(width: 6),
                                    Text(
                                      'Унших эх / баримт',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                        color: AppTheme.primaryDark,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                FormattedText(
                                  currentQ.textSnippet,
                                  style: const TextStyle(
                                    fontSize: 15.5,
                                    height: 1.55,
                                    color: AppTheme.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 18),
                        ],

                        FormattedText(
                          currentQ.prompt,
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textPrimary,
                            height: 1.38,
                          ),
                        ),
                        const SizedBox(height: 20),

                        _buildInteractiveBody(currentQ, session, notifier),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),

          // Confetti celebration
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirection: pi / 2,
              maxBlastForce: 5,
              minBlastForce: 2,
              emissionFrequency: 0.08,
              numberOfParticles: 16,
              gravity: 0.25,
              colors: const [
                AppTheme.primary,
                AppTheme.success,
                AppTheme.indigo,
                AppTheme.warning,
              ],
            ),
          ),

          // Submit action bar
          if (!session.isAnswerSubmitted)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: EdgeInsets.fromLTRB(
                  20,
                  14,
                  20,
                  MediaQuery.of(context).padding.bottom + 16,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.background.withValues(alpha: 0.96),
                  border: const Border(
                    top: BorderSide(color: AppTheme.border),
                  ),
                ),
                child: ChicButton(
                  backgroundColor: session.isCurrentAnswerSelected
                      ? AppTheme.primary
                      : AppTheme.border,
                  foregroundColor: session.isCurrentAnswerSelected
                      ? Colors.white
                      : AppTheme.textMuted,
                  onPressed: session.isCurrentAnswerSelected
                      ? () {
                          notifier.checkAnswer();
                          final updated = ref.read(quizSessionProvider);
                          if (updated.isCorrect == true) {
                            _confettiController.play();
                          }
                        }
                      : null,
                  child: const Text('Хариулт шалгах'),
                ),
              ),
            ),

          // Feedback Bottom Sheet
          if (session.isAnswerSubmitted)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: QuizBottomFeedback(
                isCorrect: session.isCorrect,
                explanation: currentQ.explanation,
                isLastQuestion: isLast,
                onContinue: () {
                  if (isLast) {
                    _showCompletionDialog(context, session);
                  } else {
                    notifier.nextQuestion();
                    if (_scrollController.hasClients) {
                      _scrollController.jumpTo(0);
                    }
                  }
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildInteractiveBody(
    Question currentQ,
    QuizSessionState session,
    QuizSessionNotifier notifier,
  ) {
    switch (currentQ.type) {
      case QuestionType.qcm:
        return Column(
          children: List.generate(currentQ.options.length, (idx) {
            return QcmOptionCard(
              index: idx,
              text: currentQ.options[idx],
              isSelected: session.selectedOptionIndex == idx,
              isSubmitted: session.isAnswerSubmitted,
              isCorrectOption: idx == currentQ.correctAnswerIndex,
              onTap: () => notifier.selectOption(idx),
            );
          }),
        );
      case QuestionType.trous:
        return FillGapWidget(
          question: currentQ,
          selectedOptionIndex: session.selectedOptionIndex,
          isSubmitted: session.isAnswerSubmitted,
          onOptionSelected: notifier.selectOption,
        );
      case QuestionType.dragDrop:
        return DragDropSentenceWidget(
          question: currentQ,
          currentWords: session.currentDragWords,
          isSubmitted: session.isAnswerSubmitted,
          onWordsChanged: notifier.updateDragWords,
        );
    }
  }

  void _showCompletionDialog(BuildContext context, QuizSessionState session) {
    final int total = session.questions.length;
    final int score = session.score;
    final int pct = total > 0 ? ((score / total) * 100).round() : 0;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        contentPadding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: AppTheme.primarySoft,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                Icons.emoji_events_rounded,
                size: 34,
                color: AppTheme.primary,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Багц дууслаа!',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '$score / $total зөв хариулт ($pct %)',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppTheme.primary,
              ),
            ),
            const SizedBox(height: 22),
            ChicButton(
              onPressed: () {
                Navigator.pop(ctx);
                ref
                    .read(quizSessionProvider.notifier)
                    .restartCurrentLearningSession();
                if (_scrollController.hasClients) {
                  _scrollController.jumpTo(0);
                }
              },
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.restart_alt_rounded, size: 18),
                  SizedBox(width: 8),
                  Text('Бүгдийг шинэчлээд дахин эхлүүлэх'),
                ],
              ),
            ),
            const SizedBox(height: 10),
            ChicButton(
              backgroundColor: AppTheme.surface,
              foregroundColor: AppTheme.textPrimary,
              side: const BorderSide(color: AppTheme.border),
              onPressed: () {
                Navigator.pop(ctx);
                Navigator.pop(context);
              },
              child: const Text('Нүүр хуудас руу буцах'),
            ),
          ],
        ),
      ),
    );
  }
}
