import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/question_model.dart';
import '../providers/quiz_provider.dart';
import '../theme/app_theme.dart';
import 'exam_quiz_screen.dart';
import 'learning_quiz_screen.dart';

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
    final int b1Count = dbState.questions.where((q) => q.level == 'B1').length;
    final int b2Count = dbState.questions.where((q) => q.level == 'B2').length;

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
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [AppTheme.primary, AppTheme.indigo],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: const Icon(
                                Icons.translate_rounded,
                                color: Colors.white,
                                size: 22,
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
                                    'Préparation TEF IRN • B1 & B2',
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
                                await ref
                                    .read(databaseProvider.notifier)
                                    .refreshRemoteData();
                                if (!context.mounted) return;
                                final latest = ref.read(databaseProvider);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    behavior: SnackBarBehavior.floating,
                                    content: Text(
                                      latest.source == 'remote'
                                          ? 'Synchronisé depuis Notion (${latest.questions.length} questions).'
                                          : 'Base locale utilisée (${latest.questions.length} questions).',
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
                                label: 'Banque active',
                                value: '${dbState.questions.length}',
                                color: AppTheme.primary,
                              ),
                              const _VerticalDividerLine(),
                              _StatChip(
                                label: 'Niveau B1',
                                value: '$b1Count',
                                color: AppTheme.success,
                              ),
                              const _VerticalDividerLine(),
                              _StatChip(
                                label: 'Niveau B2',
                                value: '$b2Count',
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
                              'Entraînement ciblé',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            Text(
                              '${dbState.categories.length} domaines',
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
                              'Aucune catégorie chargée.',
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

                            return _CategoryCard(
                              category: cat,
                              accentColor: color,
                              iconData: _mapIcon(cat.icon),
                              questionCount: qCount,
                              onTap: () => _showSubcategorySheet(
                                context,
                                ref,
                                cat,
                                color,
                                dbState.questions,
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
    WidgetRef ref,
    Category category,
    Color accentColor,
    List<Question> allQuestions,
  ) {
    final int catCount =
        allQuestions.where((q) => q.categoryId == category.id).length;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.65,
          minChildSize: 0.45,
          maxChildSize: 0.9,
          expand: false,
          builder: (_, scrollController) {
            return Container(
              decoration: const BoxDecoration(
                color: AppTheme.background,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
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
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '$catCount questions disponibles',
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
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                      children: [
                        _SubcategoryTile(
                          title: 'Tout réviser (${category.title})',
                          subtitle:
                              'Série complète mélangée sur les ${category.subcategories.length} thèmes',
                          icon: Icons.all_inclusive_rounded,
                          accentColor: accentColor,
                          count: catCount,
                          isHighlighted: true,
                          onTap: () {
                            Navigator.pop(ctx);
                            ref
                                .read(quizSessionProvider.notifier)
                                .startLearningSession(
                                  category,
                                  allQuestions: allQuestions,
                                );
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const LearningQuizScreen(),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Par sous-thème',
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
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: _SubcategoryTile(
                              title: sub.title,
                              subtitle: sub.description,
                              icon: _mapIcon(sub.icon),
                              accentColor: accentColor,
                              count: subCount,
                              onTap: subCount == 0
                                  ? null
                                  : () {
                                      Navigator.pop(ctx);
                                      ref
                                          .read(quizSessionProvider.notifier)
                                          .startLearningSession(
                                            category,
                                            subcategory: sub,
                                            allQuestions: allQuestions,
                                          );
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              const LearningQuizScreen(),
                                        ),
                                      );
                                    },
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
                  ? 'Notion...'
                  : (source == 'remote'
                      ? 'Notion live'
                      : (source == 'cache' ? 'Cache prêt' : 'Base locale')),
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
                      'Conditions réelles',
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
            'Examen Blanc TEF IRN',
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '40 questions aléatoires en 30 minutes avec bilan CECR détaillé par domaine.',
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
                Text('Lancer la simulation'),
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
  final VoidCallback onTap;

  const _CategoryCard({
    required this.category,
    required this.accentColor,
    required this.iconData,
    required this.questionCount,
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
                            '$questionCount Q',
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

class _SubcategoryTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accentColor;
  final int count;
  final bool isHighlighted;
  final VoidCallback? onTap;

  const _SubcategoryTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
    required this.count,
    this.isHighlighted = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isHighlighted ? accentColor.withValues(alpha: 0.08) : AppTheme.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isHighlighted
                  ? accentColor.withValues(alpha: 0.4)
                  : AppTheme.border,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: accentColor, size: 21),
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
                        fontSize: 13,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              PillBadge(
                label: '$count',
                backgroundColor: AppTheme.surfaceSubtle,
                textColor: AppTheme.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
