import 'dart:math';
import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/quiz_provider.dart';
import '../theme/app_theme.dart';
import 'exam_quiz_screen.dart';

class ExamResultScreen extends ConsumerStatefulWidget {
  const ExamResultScreen({super.key});

  @override
  ConsumerState<ExamResultScreen> createState() => _ExamResultScreenState();
}

class _ExamResultScreenState extends ConsumerState<ExamResultScreen> {
  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _confettiController =
        ConfettiController(duration: const Duration(seconds: 2));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final session = ref.read(quizSessionProvider);
      final total = session.questions.length;
      if (total > 0 && (session.score / total) >= 0.6) {
        _confettiController.play();
      }
    });
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  Color _parseColor(String hexString) {
    try {
      return Color(int.parse(hexString));
    } catch (_) {
      return AppTheme.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(quizSessionProvider);
    final dbState = ref.watch(databaseProvider);

    final int total = session.questions.length;
    final int score = session.score;
    final double ratio = total > 0 ? score / total : 0.0;
    final int pct = (ratio * 100).round();

    final String levelLabel;
    final String summaryText;
    final Color badgeColor;
    final Color badgeBg;

    if (ratio >= 0.85) {
      levelLabel = 'B2 түвшин баталгаажлаа';
      summaryText =
          'TEF IRN-ий дүрэм, албан бичиг баримтыг маш сайн эзэмшсэн байна.';
      badgeColor = AppTheme.indigo;
      badgeBg = AppTheme.indigoSoft;
    } else if (ratio >= 0.60) {
      levelLabel = 'B1 түвшин эзэмшсэн';
      summaryText =
          'Ерөнхий түвшин сайн байна. B2 түвшний нарийвчилсан дүрмүүдийг үргэлжлүүлэн бататгаарай.';
      badgeColor = AppTheme.success;
      badgeBg = AppTheme.successSoft;
    } else {
      levelLabel = 'A2 түвшин • Ахиж байна';
      summaryText =
          'Тогтмол ахиц гаргахын тулд сэдэв тус бүрээр чиглэсэн дасгалаа үргэлжлүүлээрэй.';
      badgeColor = AppTheme.warning;
      badgeBg = AppTheme.warningSoft;
    }

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Шалгалтын дүн'),
        actions: [
          IconButton(
            icon: const Icon(Icons.close_rounded),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: AppTheme.border),
                  ),
                  child: Column(
                    children: [
                      PillBadge(
                        label: levelLabel,
                        backgroundColor: badgeBg,
                        textColor: badgeColor,
                        icon: Icons.verified_rounded,
                      ),
                      const SizedBox(height: 18),
                      SizedBox(
                        width: 124,
                        height: 124,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            CircularProgressIndicator(
                              value: ratio,
                              strokeWidth: 10,
                              strokeCap: StrokeCap.round,
                              backgroundColor: AppTheme.surfaceSubtle,
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(badgeColor),
                            ),
                            Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    '$pct %',
                                    style: const TextStyle(
                                      fontSize: 28,
                                      fontWeight: FontWeight.w800,
                                      color: AppTheme.textPrimary,
                                      fontFeatures: [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    '$score / $total',
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppTheme.textMuted,
                                      fontFeatures: [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        summaryText,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 14.5,
                          color: AppTheme.textSecondary,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ).animate().fadeIn(duration: 280.ms),

                const SizedBox(height: 24),
                Text(
                  'Чиглэл тус бүрийн задаргаа',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),

                ...dbState.categories.map((cat) {
                  int catTotal = 0;
                  int catCorrect = 0;
                  for (int i = 0; i < session.questions.length; i++) {
                    if (session.questions[i].categoryId == cat.id) {
                      catTotal++;
                      if (session.userResults[i] == true) {
                        catCorrect++;
                      }
                    }
                  }
                  final double catRatio =
                      catTotal > 0 ? catCorrect / catTotal : 0.0;
                  final Color catColor = _parseColor(cat.color);

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppTheme.surface,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppTheme.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  cat.title,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.textPrimary,
                                  ),
                                ),
                              ),
                              Text(
                                '$catCorrect / $catTotal',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: catColor,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(99),
                            child: LinearProgressIndicator(
                              value: catRatio,
                              minHeight: 8,
                              backgroundColor: AppTheme.surfaceSubtle,
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(catColor),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),

                const SizedBox(height: 20),
                ChicButton(
                  onPressed: () {
                    ref
                        .read(quizSessionProvider.notifier)
                        .startExamSession(dbState.questions);
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ExamQuizScreen(),
                      ),
                    );
                  },
                  child: const Text('Шинэ жишиг шалгалт'),
                ),
                const SizedBox(height: 10),
                ChicButton(
                  backgroundColor: AppTheme.surface,
                  foregroundColor: AppTheme.textPrimary,
                  side: const BorderSide(color: AppTheme.border),
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Нүүр хуудас руу буцах'),
                ),
              ],
            ),
          ),

          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirection: pi / 2,
              emissionFrequency: 0.06,
              numberOfParticles: 20,
              gravity: 0.25,
              colors: const [
                AppTheme.primary,
                AppTheme.success,
                AppTheme.indigo,
                AppTheme.warning,
              ],
            ),
          ),
        ],
      ),
    );
  }
}
