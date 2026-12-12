import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/question_model.dart';
import '../providers/quiz_provider.dart';
import '../services/progress_service.dart';
import '../theme/app_theme.dart';
import 'exam_quiz_screen.dart';
import 'learning_quiz_screen.dart';
import 'lesson_screen.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  IconData _mapIcon(String name) {
    switch (name) {
      case 'history_edu':
        return Icons.history_edu_rounded;
      case 'spellcheck':
        return Icons.spellcheck_rounded;
      case 'article':
        return Icons.article_rounded;
      case 'edit_note':
        return Icons.edit_note_rounded;
      case 'text_fields':
        return Icons.text_fields_rounded;
      case 'done_all':
        return Icons.done_all_rounded;
      case 'layers':
        return Icons.layers_rounded;
      case 'star':
        return Icons.star_rounded;
      case 'person':
        return Icons.person_rounded;
      case 'category':
        return Icons.category_rounded;
      case 'link':
        return Icons.link_rounded;
      case 'merge_type':
        return Icons.merge_type_rounded;
      case 'account_balance':
        return Icons.account_balance_rounded;
      case 'local_hospital':
        return Icons.local_hospital_rounded;
      case 'child_care':
        return Icons.child_care_rounded;
      case 'shopping_bag':
        return Icons.shopping_bag_rounded;
      case 'mail':
        return Icons.mail_rounded;
      case 'work':
        return Icons.work_rounded;
      case 'family_restroom':
        return Icons.family_restroom_rounded;
      case 'home':
        return Icons.home_rounded;
      case 'alt_route':
        return Icons.alt_route_rounded;
      case 'auto_stories':
        return Icons.auto_stories_rounded;
      case 'medical_services':
        return Icons.medical_services_rounded;
      case 'gavel':
        return Icons.gavel_rounded;
      case 'description':
        return Icons.description_rounded;
      case 'chat':
        return Icons.chat_rounded;
      default:
        return Icons.menu_book_rounded;
    }
  }

  Color _parseColor(String hexString) {
    try {
      return Color(int.parse(hexString));
    } catch (_) {
      return AppTheme.primary;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dbState = ref.watch(databaseProvider);

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: dbState.isLoading
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                color: AppTheme.primary,
                onRefresh: () =>
                    ref.read(databaseProvider.notifier).refreshRemoteData(),
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    // Header
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(13),
                              child: Image.asset(
                                'assets/images/app_icon.png',
                                width: 44,
                                height: 44,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      colors: [
                                        AppTheme.primary,
                                        AppTheme.indigo,
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(13),
                                  ),
                                  child: const Icon(
                                    Icons.menu_book_rounded,
                                    color: Colors.white,
                                    size: 22,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'PocketLingo',
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineMedium,
                                  ),
                                  const Text(
                                    'TEF IRN бэлтгэл • B1 & B2',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                      color: AppTheme.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            _SyncStatusPill(
                              isSyncing: dbState.isSyncing,
                              source: dbState.source,
                              onTap: () async {
                                final bool updated = await ref
                                    .read(databaseProvider.notifier)
                                    .refreshRemoteData();
                                if (!context.mounted) return;
                                final latest = ref.read(databaseProvider);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    behavior: SnackBarBehavior.floating,
                                    content: Text(
                                      updated
                                          ? 'Шинэчлэгдлээ (${latest.lessons.length} хичээл, ${latest.questions.length} дасгал).'
                                          : 'Шинэчилж чадсангүй — дотоод сан ашиглаж байна (${latest.questions.length} дасгал).',
                                    ),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Real Corpus Overview Strip
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 6, 20, 18),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.surface,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: AppTheme.border),
                          ),
                          child: Row(
                            children: [
                              _StatChip(
                                label: 'Дасгал',
                                value: '${dbState.questions.length}',
                                color: AppTheme.primary,
                              ),
                              const _VerticalDividerLine(),
                              _StatChip(
                                label: 'Хичээл',
                                value: '${dbState.lessons.length}',
                                color: AppTheme.success,
                              ),
                              const _VerticalDividerLine(),
                              const _StatChip(
                                label: 'Түвшин',
                                value: 'B1–B2',
                                color: AppTheme.indigo,
                              ),
                            ],
                          ),
                        ),
                      ).animate().fadeIn(duration: 260.ms),
                    ),

                    // Exam Simulation Hero Card
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: _ExamHeroCard(
                          enabled: dbState.questions.isNotEmpty,
                          onStart: () {
                            ref
                                .read(quizSessionProvider.notifier)
                                .startExamSession(dbState.questions);
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const ExamQuizScreen(),
                              ),
                            );
                          },
                        ),
                      ).animate().fadeIn(duration: 300.ms).slideY(
                            begin: 0.04,
                            end: 0,
                            duration: 300.ms,
                          ),
                    ),

                    // Section Title
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 26, 20, 12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Хичээл ба дасгал',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            Text(
                              '${dbState.categories.length} чиглэл',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // Categories List
                    if (dbState.categories.isEmpty)
                      const SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.all(24),
                          child: Center(
                            child: Text(
                              'Ангилал ачаалагдаагүй байна.',
                              style: TextStyle(color: AppTheme.textMuted),
                            ),
                          ),
                        ),
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
                        sliver: SliverList.separated(
                          itemCount: dbState.categories.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final cat = dbState.categories[index];
                            final Color color = _parseColor(cat.color);
                            final int qCount = dbState.questions
                                .where((q) => q.categoryId == cat.id)
                                .length;
                            final int lCount = dbState.lessons
                                .where((l) => l.categoryId == cat.id)
                                .length;

                            return _CategoryCard(
                              category: cat,
                              accentColor: color,
                              iconData: _mapIcon(cat.icon),
                              questionCount: qCount,
                              lessonCount: lCount,
                              onTap: () => _showSubcategorySheet(
                                context,
                                cat,
                                color,
                              ),
                            ).animate().fadeIn(
                                  delay: (60 * index).ms,
                                  duration: 240.ms,
                                );
                          },
                        ),
                      ),
                  ],
                ),
              ),
      ),
    );
  }

  void _showSubcategorySheet(
    BuildContext context,
    Category category,
    Color accentColor,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.72,
          minChildSize: 0.45,
          maxChildSize: 0.92,
          expand: false,
          builder: (_, scrollController) {
            return Consumer(
              builder: (sheetCtx, ref, _) {
                final dbState = ref.watch(databaseProvider);
                final progressMap = ref.watch(progressProvider);
                final allQuestions = dbState.questions;
                final allLessons = dbState.lessons;

                final int catCount = allQuestions
                    .where((q) => q.categoryId == category.id)
                    .length;
                final catScope = ProgressService.scopeKeyFor(category.id);
                final TopicProgress? catProgress = progressMap[catScope];

                return Container(
                  decoration: const BoxDecoration(
                    color: AppTheme.background,
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(28)),
                  ),
                  child: Column(
                    children: [
                      const SizedBox(height: 12),
                      Container(
                        width: 42,
                        height: 4,
                        decoration: BoxDecoration(
                          color: AppTheme.borderStrong,
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 18, 20, 14),
                        child: Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: accentColor.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Icon(
                                _mapIcon(category.icon),
                                color: accentColor,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    category.title,
                                    style:
                                        Theme.of(context).textTheme.titleLarge,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '$catCount дасгал • ${category.subcategories.length} хичээл',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: AppTheme.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: ListView(
                          controller: scrollController,
                          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
                          children: [
                            // Full category mixed practice card
                            _TopicActionCard(
                              title: 'Бүгдийг давтах (${category.title})',
                              subtitle:
                                  'Тухайн чиглэлийн бүх холимог багц',
                              icon: Icons.all_inclusive_rounded,
                              accentColor: accentColor,
                              totalQuestions: catCount,
                              progress: catProgress,
                              isHighlighted: true,
                              onStartExercises: catCount == 0
                                  ? null
                                  : () {
                                      final bool forceReset =
                                          catProgress?.isCompleted == true;
                                      Navigator.pop(ctx);
                                      ref
                                          .read(quizSessionProvider.notifier)
                                          .startLearningSession(
                                            category,
                                            allQuestions: allQuestions,
                                            forceReset: forceReset,
                                          );
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              const LearningQuizScreen(),
                                        ),
                                      );
                                    },
                              onResetProgress: catProgress == null
                                  ? null
                                  : () => ref
                                      .read(progressProvider.notifier)
                                      .resetProgress(catScope),
                            ),
                            const SizedBox(height: 18),
                            const Text(
                              'Сэдэвчилсэн хичээл ба дасгалууд',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.textMuted,
                              ),
                            ),
                            const SizedBox(height: 10),
                            ...category.subcategories.map((sub) {
                              final int subCount = allQuestions
                                  .where((q) => q.subcategoryId == sub.id)
                                  .length;
                              final String subScope =
                                  ProgressService.scopeKeyFor(
                                category.id,
                                subcategoryId: sub.id,
                              );
                              final TopicProgress? subProgress =
                                  progressMap[subScope];
                              final Lesson? subLesson = allLessons
                                  .cast<Lesson?>()
                                  .firstWhere(
                                    (l) =>
                                        l?.subcategoryId == sub.id ||
                                        l?.id == sub.id,
                                    orElse: () => null,
                                  );

                              return Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: _TopicActionCard(
                                  title: sub.title,
                                  subtitle: sub.description,
                                  icon: _mapIcon(sub.icon),
                                  accentColor: accentColor,
                                  totalQuestions: subCount,
                                  progress: subProgress,
                                  lesson: subLesson,
                                  onOpenLesson: subLesson == null
                                      ? null
                                      : () {
                                          Navigator.pop(ctx);
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) => LessonScreen(
                                                category: category,
                                                subcategory: sub,
                                                lesson: subLesson,
                                              ),
                                            ),
                                          );
                                        },
                                  onStartExercises: subCount == 0
                                      ? null
                                      : () {
                                          final bool forceReset =
                                              subProgress?.isCompleted == true;
                                          Navigator.pop(ctx);
                                          ref
                                              .read(
                                                  quizSessionProvider.notifier)
                                              .startLearningSession(
                                                category,
                                                subcategory: sub,
                                                allQuestions: allQuestions,
                                                forceReset: forceReset,
                                              );
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) =>
                                                  const LearningQuizScreen(),
                                            ),
                                          );
                                        },
                                  onResetProgress: subProgress == null
                                      ? null
                                      : () => ref
                                          .read(progressProvider.notifier)
                                          .resetProgress(subScope),
                                ),
                              );
                            }),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}

class _SyncStatusPill extends StatelessWidget {
  final bool isSyncing;
  final String source;
  final VoidCallback onTap;

  const _SyncStatusPill({
    required this.isSyncing,
    required this.source,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool isOnlineSynced = source == 'remote' || source == 'cache';
    final Color bg = isSyncing
        ? AppTheme.primarySoft
        : (isOnlineSynced ? AppTheme.successSoft : AppTheme.surfaceSubtle);
    final Color fg = isSyncing
        ? AppTheme.primaryDark
        : (isOnlineSynced ? AppTheme.success : AppTheme.textSecondary);

    return InkWell(
      onTap: isSyncing ? null : onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        constraints: const BoxConstraints(minHeight: 36),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isSyncing)
              SizedBox(
                width: 13,
                height: 13,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: fg,
                ),
              )
            else
              Icon(
                isOnlineSynced
                    ? Icons.cloud_done_rounded
                    : Icons.sync_rounded,
                size: 15,
                color: fg,
              ),
            const SizedBox(width: 6),
            Text(
              isSyncing
                  ? 'Шинэчилж байна...'
                  : (source == 'remote'
                      ? 'Updated'
                      : (source == 'cache' ? 'Кэш бэлэн' : 'Дотоод сан')),
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: fg,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatChip({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: color,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppTheme.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class _VerticalDividerLine extends StatelessWidget {
  const _VerticalDividerLine();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 30,
      color: AppTheme.border,
    );
  }
}

class _ExamHeroCard extends StatelessWidget {
  final bool enabled;
  final VoidCallback onStart;

  const _ExamHeroCard({
    required this.enabled,
    required this.onStart,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          colors: [Color(0xFF1E3A8A), Color(0xFF2563EB), Color(0xFF4F46E5)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.timer_outlined, color: Colors.white, size: 14),
                    SizedBox(width: 5),
                    Text(
                      'Бодит нөхцөл',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Text(
            'TEF IRN жишиг шалгалт',
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '30 минутад 40 санамсаргүй асуулт, чиглэл тус бүрийн CECR нарийвчилсан үнэлгээтэй.',
            style: TextStyle(
              fontSize: 14,
              height: 1.45,
              color: Colors.white.withValues(alpha: 0.88),
            ),
          ),
          const SizedBox(height: 18),
          ChicButton(
            backgroundColor: Colors.white,
            foregroundColor: AppTheme.primaryDark,
            height: 50,
            onPressed: enabled ? onStart : null,
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Шалгалт эхлүүлэх'),
                SizedBox(width: 8),
                Icon(Icons.arrow_forward_rounded, size: 18),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  final Category category;
  final Color accentColor;
  final IconData iconData;
  final int questionCount;
  final int lessonCount;
  final VoidCallback onTap;

  const _CategoryCard({
    required this.category,
    required this.accentColor,
    required this.iconData,
    required this.questionCount,
    required this.lessonCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.surface,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppTheme.border),
          ),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(iconData, color: accentColor, size: 26),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            category.title,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.surfaceSubtle,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            lessonCount > 0
                                ? '$lessonCount хичээл • $questionCount асуулт'
                                : '$questionCount асуулт',
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      category.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13.5,
                        color: AppTheme.textSecondary,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppTheme.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TopicActionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accentColor;
  final int totalQuestions;
  final TopicProgress? progress;
  final Lesson? lesson;
  final bool isHighlighted;
  final VoidCallback? onOpenLesson;
  final VoidCallback? onStartExercises;
  final VoidCallback? onResetProgress;

  const _TopicActionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
    required this.totalQuestions,
    this.progress,
    this.lesson,
    this.isHighlighted = false,
    this.onOpenLesson,
    required this.onStartExercises,
    this.onResetProgress,
  });

  @override
  Widget build(BuildContext context) {
    final bool isCompleted = progress?.isCompleted == true;
    final bool hasResume =
        progress != null && !isCompleted && progress!.currentIndex > 0;

    final String statusText;
    final Color statusBg;
    final Color statusFg;
    if (isCompleted) {
      statusText = 'Дууссан ${progress!.correctCount}/$totalQuestions';
      statusBg = AppTheme.successSoft;
      statusFg = AppTheme.success;
    } else if (hasResume) {
      statusText = 'Явц ${progress!.currentIndex + 1}/$totalQuestions';
      statusBg = AppTheme.primarySoft;
      statusFg = AppTheme.primaryDark;
    } else {
      statusText = '$totalQuestions асуулт';
      statusBg = AppTheme.surfaceSubtle;
      statusFg = AppTheme.textSecondary;
    }

    final String exerciseLabel;
    if (isCompleted) {
      exerciseLabel = 'Шинэчлээд дахин хийх';
    } else if (hasResume) {
      exerciseLabel = 'Үргэлжлүүлэх (${progress!.currentIndex + 1}/$totalQuestions)';
    } else {
      exerciseLabel = 'Дасгал ($totalQuestions)';
    }

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: isHighlighted
            ? accentColor.withValues(alpha: 0.08)
            : AppTheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isHighlighted
              ? accentColor.withValues(alpha: 0.4)
              : AppTheme.border,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: accentColor, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              PillBadge(
                label: statusText,
                backgroundColor: statusBg,
                textColor: statusFg,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              if (onOpenLesson != null) ...[
                Expanded(
                  flex: 4,
                  child: OutlinedButton.icon(
                    onPressed: onOpenLesson,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.textPrimary,
                      side: const BorderSide(color: AppTheme.borderStrong),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(Icons.menu_book_rounded, size: 16),
                    label: Text(
                      'Хичээл${lesson?.duration != null ? ' (${lesson!.duration})' : ''}',
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
              ],
              Expanded(
                flex: 5,
                child: FilledButton.icon(
                  onPressed: onStartExercises,
                  style: FilledButton.styleFrom(
                    backgroundColor:
                        isCompleted ? AppTheme.success : accentColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: Icon(
                    isCompleted
                        ? Icons.restart_alt_rounded
                        : (hasResume
                            ? Icons.play_arrow_rounded
                            : Icons.quiz_rounded),
                    size: 17,
                  ),
                  label: Text(
                    exerciseLabel,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              if (hasResume && onResetProgress != null) ...[
                const SizedBox(width: 6),
                IconButton(
                  tooltip: 'Бүгдийг шинэчлэх',
                  onPressed: onResetProgress,
                  icon: const Icon(
                    Icons.restart_alt_rounded,
                    color: AppTheme.textMuted,
                    size: 20,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
