import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'formatted_text.dart';

class QuizBottomFeedback extends StatelessWidget {
  final bool isCorrect;
  final String explanation;
  final VoidCallback onContinue;
  final bool isLastQuestion;

  const QuizBottomFeedback({
    super.key,
    required this.isCorrect,
    required this.explanation,
    required this.onContinue,
    this.isLastQuestion = false,
  });

  @override
  Widget build(BuildContext context) {
    final Color accent = isCorrect ? AppTheme.success : AppTheme.error;
    final Color softBg = isCorrect
        ? const Color(0xFFECFDF5)
        : const Color(0xFFFFF1F2);

    return Material(
      color: Colors.transparent,
      child: Container(
        padding: EdgeInsets.fromLTRB(
          20,
          18,
          20,
          MediaQuery.of(context).padding.bottom + 18,
        ),
        decoration: BoxDecoration(
          color: softBg,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          border: Border(
            top: BorderSide(color: accent.withValues(alpha: 0.35), width: 1.5),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 20,
              offset: const Offset(0, -6),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: accent,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    isCorrect ? Icons.check_rounded : Icons.close_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  isCorrect ? 'Маш зөв хариуллаа!' : 'Дахин давтах хэрэгтэй',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: accent,
                  ),
                ),
              ],
            ),
            if (explanation.trim().isNotEmpty) ...[
              const SizedBox(height: 10),
              FormattedText(
                explanation,
                style: const TextStyle(
                  fontSize: 14.5,
                  color: AppTheme.textPrimary,
                  fontWeight: FontWeight.w500,
                  height: 1.45,
                ),
              ),
            ],
            const SizedBox(height: 16),
            ChicButton(
              backgroundColor: accent,
              onPressed: onContinue,
              child: Text(
                isLastQuestion ? 'Үр дүнг харах' : 'Дараагийн асуулт',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
