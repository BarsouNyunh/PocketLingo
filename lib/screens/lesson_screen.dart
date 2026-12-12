import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/question_model.dart';
import '../providers/quiz_provider.dart';
import '../services/progress_service.dart';
import '../theme/app_theme.dart';
import '../widgets/formatted_text.dart';
import 'learning_quiz_screen.dart';

class LessonScreen extends ConsumerWidget {
  final Category category;
  final SubCategory? subcategory;
  final Lesson lesson;

  const LessonScreen({
    super.key,
    required this.category,
    this.subcategory,
    required this.lesson,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dbState = ref.watch(databaseProvider);
    final progressMap = ref.watch(progressProvider);

    final String scopeKey = ProgressService.scopeKeyFor(
      category.id,
      subcategoryId: subcategory?.id,
    );
    final TopicProgress? progress = progressMap[scopeKey];
    final int qCount = subcategory != null
        ? dbState.questions
            .where((q) =>
                q.categoryId == category.id &&
                q.subcategoryId == subcategory!.id)
            .length
        : dbState.questions.where((q) => q.categoryId == category.id).length;

    final String ctaLabel;
    if (progress != null && progress.isCompleted) {
      ctaLabel = 'Бүгдийг шинэчлээд дасгал хийх ($qCount)';
    } else if (progress != null && progress.currentIndex > 0) {
      ctaLabel =
          'Дасгалаа үргэлжлүүлэх (${progress.currentIndex + 1}/$qCount)';
    } else {
      ctaLabel = 'Дасгал руу шилжих ($qCount)';
    }

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.background,
        title: const Text('Хичээлийн хуудас'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Badges
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    PillBadge(
                      label: category.title,
                      backgroundColor: AppTheme.primarySoft,
                      textColor: AppTheme.primaryDark,
                    ),
                    PillBadge(
                      label: lesson.level,
                      backgroundColor: AppTheme.indigoSoft,
                      textColor: AppTheme.indigo,
                    ),
                    PillBadge(
                      label: lesson.duration,
                      backgroundColor: AppTheme.surfaceSubtle,
                      textColor: AppTheme.textSecondary,
                      icon: Icons.schedule_rounded,
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                Text(
                  lesson.title,
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                        fontSize: 25,
                      ),
                ),

                if (lesson.objective.trim().isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceTint,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: AppTheme.primary.withValues(alpha: 0.25),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.track_changes_rounded,
                          color: AppTheme.primary,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'TEF IRN зорилго',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.primaryDark,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                lesson.objective,
                                style: const TextStyle(
                                  fontSize: 14.5,
                                  height: 1.45,
                                  color: AppTheme.textPrimary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                if (lesson.rules.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  const _SectionHeading(
                    icon: Icons.rule_rounded,
                    title: 'Гол дүрэм, анхаарах зүйлс',
                    color: AppTheme.primary,
                  ),
                  const SizedBox(height: 12),
                  ...List.generate(lesson.rules.length, (i) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Container(
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: AppTheme.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppTheme.border),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 26,
                              height: 26,
                              decoration: BoxDecoration(
                                color: AppTheme.primarySoft,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                '${i + 1}',
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w800,
                                  color: AppTheme.primaryDark,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: FormattedText(
                                lesson.rules[i],
                                style: const TextStyle(
                                  fontSize: 14.5,
                                  height: 1.48,
                                  color: AppTheme.textPrimary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ],

                if (lesson.examples.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  const _SectionHeading(
                    icon: Icons.format_quote_rounded,
                    title: 'Бодит жишээнүүд',
                    color: AppTheme.success,
                  ),
                  const SizedBox(height: 12),
                  ...lesson.examples.map((ex) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Container(
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF0FDF4),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppTheme.success.withValues(alpha: 0.25),
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.check_circle_outline_rounded,
                              size: 18,
                              color: AppTheme.success,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: FormattedText(
                                ex,
                                style: const TextStyle(
                                  fontSize: 14.5,
                                  height: 1.5,
                                  color: AppTheme.textPrimary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ],

                if (lesson.pitfalls.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  const _SectionHeading(
                    icon: Icons.warning_amber_rounded,
                    title: 'Түгээмэл гаргадаг алдаа',
                    color: AppTheme.warning,
                  ),
                  const SizedBox(height: 12),
                  ...lesson.pitfalls.map((pitfall) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Container(
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFFBEB),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppTheme.warning.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.lightbulb_outline_rounded,
                              size: 18,
                              color: AppTheme.warning,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: FormattedText(
                                pitfall,
                                style: const TextStyle(
                                  fontSize: 14.5,
                                  height: 1.48,
                                  color: AppTheme.textPrimary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              ],
            ),
          ),
      bottomNavigationBar: qCount > 0
          ? Container(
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
                onPressed: () {
                  final bool shouldReset =
                      progress != null && progress.isCompleted;
                  ref
                      .read(quizSessionProvider.notifier)
                      .startLearningSession(
                        category,
                        subcategory: subcategory,
                        allQuestions: dbState.questions,
                        forceReset: shouldReset,
                      );
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const LearningQuizScreen(),
                    ),
                  );
                },
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(ctaLabel),
                    const SizedBox(width: 8),
                    const Icon(Icons.arrow_forward_rounded, size: 18),
                  ],
                ),
              ),
            )
          : null,
    );
  }
}

class _SectionHeading extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color color;

  const _SectionHeading({
    required this.icon,
    required this.title,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(width: 8),
        Text(
          title,
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ],
    );
  }
}
