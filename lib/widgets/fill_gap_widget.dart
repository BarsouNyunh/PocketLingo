import 'package:flutter/material.dart';
import '../models/question_model.dart';
import '../theme/app_theme.dart';
import 'formatted_text.dart';
import 'qcm_option_card.dart';

class FillGapWidget extends StatelessWidget {
  final Question question;
  final int? selectedOptionIndex;
  final bool isSubmitted;
  final ValueChanged<int> onOptionSelected;

  const FillGapWidget({
    super.key,
    required this.question,
    required this.selectedOptionIndex,
    required this.isSubmitted,
    required this.onOptionSelected,
  });

  @override
  Widget build(BuildContext context) {
    final String? selectedText = (selectedOptionIndex != null &&
            selectedOptionIndex! >= 0 &&
            selectedOptionIndex! < question.options.length)
        ? question.options[selectedOptionIndex!]
        : null;

    final bool isCorrect =
        isSubmitted && selectedOptionIndex == question.correctAnswerIndex;

    final Color gapBg = isSubmitted
        ? (isCorrect ? AppTheme.successSoft : AppTheme.errorSoft)
        : (selectedText != null ? AppTheme.primarySoft : AppTheme.surfaceSubtle);
    final Color gapBorder = isSubmitted
        ? (isCorrect ? AppTheme.success : AppTheme.error)
        : (selectedText != null ? AppTheme.primary : AppTheme.borderStrong);
    final Color gapTextColor = isSubmitted
        ? (isCorrect ? AppTheme.success : AppTheme.error)
        : (selectedText != null ? AppTheme.primaryDark : AppTheme.textMuted);

    final parts = question.textSnippet.split('___');
    final TextStyle snippetStyle = TextStyle(
      fontSize: 17,
      height: 1.7,
      fontWeight: FontWeight.w500,
      color: AppTheme.textPrimary,
      fontFamily: Theme.of(context).textTheme.bodyLarge?.fontFamily,
    );

    final List<InlineSpan> spans = [];
    for (int i = 0; i < parts.length; i++) {
      spans.addAll(
        FormattedText.parseFormattedTextSpans(parts[i], baseStyle: snippetStyle),
      );
      if (i < parts.length - 1) {
        spans.add(
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              margin: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
              decoration: BoxDecoration(
                color: gapBg,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: gapBorder, width: 1.5),
              ),
              child: Text(
                selectedText ?? '   ?   ',
                style: TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w700,
                  color: gapTextColor,
                ),
              ),
            ),
          ),
        );
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppTheme.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceTint,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.edit_note_rounded,
                      size: 16,
                      color: AppTheme.primary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Phrase à compléter',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textMuted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              RichText(text: TextSpan(children: spans)),
            ],
          ),
        ),
        const SizedBox(height: 20),
        ...List.generate(question.options.length, (idx) {
          return QcmOptionCard(
            index: idx,
            text: question.options[idx],
            isSelected: selectedOptionIndex == idx,
            isSubmitted: isSubmitted,
            isCorrectOption: idx == question.correctAnswerIndex,
            onTap: () => onOptionSelected(idx),
          );
        }),
      ],
    );
  }
}
