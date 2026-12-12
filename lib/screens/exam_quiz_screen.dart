import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/question_model.dart';
import '../providers/quiz_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/drag_drop_sentence_widget.dart';
import '../widgets/fill_gap_widget.dart';
import '../widgets/formatted_text.dart';
import '../widgets/qcm_option_card.dart';
import 'exam_result_screen.dart';

class ExamQuizScreen extends ConsumerStatefulWidget {
  const ExamQuizScreen({super.key});

  @override
  ConsumerState<ExamQuizScreen> createState() => _ExamQuizScreenState();
}

class _ExamQuizScreenState extends ConsumerState<ExamQuizScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  String _formatTimer(int totalSeconds) {
    final int mins = totalSeconds ~/ 60;
    final int secs = totalSeconds % 60;
    return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  Future<void> _confirmExit(
    BuildContext context,
    QuizSessionNotifier notifier,
  ) async {
    notifier.pauseExam();
    final bool? shouldQuit = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: const Text('Quitter l\'examen ?'),
        content: const Text(
          'Votre simulation en cours sera annulée et le résultat ne sera pas enregistré.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Reprendre'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: AppTheme.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Quitter'),
          ),
        ],
      ),
    );

    if (shouldQuit == true) {
      notifier.finishExam();
      if (context.mounted) {
        Navigator.pop(context);
      }
    } else {
      notifier.resumeExam();
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<QuizSessionState>(quizSessionProvider, (prev, next) {
      if (next.isExamFinished && !(prev?.isExamFinished ?? false) && mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const ExamResultScreen()),
        );
      }
    });

    final session = ref.watch(quizSessionProvider);
    final notifier = ref.read(quizSessionProvider.notifier);
    final currentQ = session.currentQuestion;

    if (currentQ == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Examen Blanc')),
        body: const Center(child: Text('Chargement de l\'épreuve...')),
      );
    }

    final int total = session.questions.length;
    final double progress = (session.currentIndex + 1) / total;
    final bool isLast = session.currentIndex >= total - 1;
    final bool isUrgent = session.timeRemainingSeconds <= 60;
    final bool isLow = session.timeRemainingSeconds <= 300 && !isUrgent;

    final Color timerBg = isUrgent
        ? AppTheme.errorSoft
        : (isLow ? AppTheme.warningSoft : AppTheme.surfaceSubtle);
    final Color timerFg = isUrgent
        ? AppTheme.error
        : (isLow ? AppTheme.warning : AppTheme.textPrimary);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _confirmExit(context, notifier);
        }
      },
      child: Scaffold(
        backgroundColor: AppTheme.background,
        appBar: AppBar(
          backgroundColor: AppTheme.background,
          leading: IconButton(
            icon: const Icon(Icons.close_rounded),
            tooltip: 'Quitter l\'examen',
            onPressed: () => _confirmExit(context, notifier),
          ),
          titleSpacing: 0,
          title: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Question ${session.currentIndex + 1} sur $total',
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(height: 5),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 6,
                        backgroundColor: AppTheme.border,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          AppTheme.indigo,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: timerBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.timer_outlined, size: 15, color: timerFg),
                    const SizedBox(width: 4),
                    Text(
                      _formatTimer(session.timeRemainingSeconds),
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: timerFg,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: Icon(
                  session.isExamPaused
                      ? Icons.play_arrow_rounded
                      : Icons.pause_rounded,
                ),
                tooltip: session.isExamPaused ? 'Reprendre' : 'Pause',
                onPressed: notifier.togglePauseExam,
              ),
            ],
          ),
        ),
        body: Stack(
          children: [
            Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    controller: _scrollController,
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 120),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      child: Column(
                        key: ValueKey(currentQ.id),
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              PillBadge(
                                label: 'Niveau ${currentQ.level}',
                                backgroundColor: currentQ.level == 'B2'
                                    ? AppTheme.indigoSoft
                                    : AppTheme.successSoft,
                                textColor: currentQ.level == 'B2'
                                    ? AppTheme.indigo
                                    : AppTheme.success,
                              ),
                              const SizedBox(width: 8),
                              const PillBadge(
                                label: 'Mode Examen',
                                backgroundColor: AppTheme.surfaceSubtle,
                                textColor: AppTheme.textSecondary,
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          if (currentQ.textSnippet.trim().isNotEmpty &&
                              currentQ.type != QuestionType.trous) ...[
                            Container(
                              padding: const EdgeInsets.all(18),
                              decoration: BoxDecoration(
                                color: AppTheme.surfaceTint,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color:
                                      AppTheme.primary.withValues(alpha: 0.25),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Row(
                                    children: [
                                      Icon(
                                        Icons.article_outlined,
                                        size: 16,
                                        color: AppTheme.primary,
                                      ),
                                      SizedBox(width: 6),
                                      Text(
                                        'Document à lire',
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
                          _buildQuestionWidget(currentQ, session, notifier),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),

            // Bottom Next/Finish Bar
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
                      ? AppTheme.indigo
                      : AppTheme.textSecondary,
                  onPressed: () {
                    notifier.checkAnswer();
                    notifier.nextQuestion();
                    if (_scrollController.hasClients) {
                      _scrollController.jumpTo(0);
                    }
                  },
                  child: Text(
                    isLast
                        ? 'Terminer l\'examen'
                        : (session.isCurrentAnswerSelected
                            ? 'Valider et continuer'
                            : 'Passer la question'),
                  ),
                ),
              ),
            ),

            // Pause Overlay
            if (session.isExamPaused)
              Positioned.fill(
                child: Container(
                  color: AppTheme.textPrimary.withValues(alpha: 0.65),
                  padding: const EdgeInsets.all(24),
                  alignment: Alignment.center,
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppTheme.surface,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            color: AppTheme.indigoSoft,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: const Icon(
                            Icons.pause_rounded,
                            size: 32,
                            color: AppTheme.indigo,
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Examen en pause',
                          style: TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Le chronomètre est suspendu. Reprenez dès que vous êtes prêt.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 22),
                        ChicButton(
                          backgroundColor: AppTheme.indigo,
                          onPressed: notifier.resumeExam,
                          child: const Text('Reprendre l\'épreuve'),
                        ),
                        const SizedBox(height: 10),
                        TextButton(
                          style: TextButton.styleFrom(
                            foregroundColor: AppTheme.error,
                          ),
                          onPressed: () => _confirmExit(context, notifier),
                          child: const Text('Abandonner l\'examen'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuestionWidget(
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
              isSubmitted: false,
              onTap: () => notifier.selectOption(idx),
            );
          }),
        );
      case QuestionType.trous:
        return FillGapWidget(
          question: currentQ,
          selectedOptionIndex: session.selectedOptionIndex,
          isSubmitted: false,
          onOptionSelected: notifier.selectOption,
        );
      case QuestionType.dragDrop:
        return DragDropSentenceWidget(
          question: currentQ,
          currentWords: session.currentDragWords,
          isSubmitted: false,
          onWordsChanged: notifier.updateDragWords,
        );
    }
  }
}
