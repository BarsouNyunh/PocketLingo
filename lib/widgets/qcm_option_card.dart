import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'formatted_text.dart';

class QcmOptionCard extends StatelessWidget {
  final String text;
  final int index;
  final bool isSelected;
  final bool isSubmitted;
  final bool isCorrectOption;
  final VoidCallback? onTap;

  const QcmOptionCard({
    super.key,
    required this.text,
    required this.index,
    required this.isSelected,
    this.isSubmitted = false,
    this.isCorrectOption = false,
    required this.onTap,
  });

  static const _letters = ['A', 'B', 'C', 'D', 'E', 'F'];

  @override
  Widget build(BuildContext context) {
    final String letter = index < _letters.length ? _letters[index] : '${index + 1}';

    Color bgColor = AppTheme.surface;
    Color borderColor = AppTheme.border;
    Color badgeBg = AppTheme.surfaceSubtle;
    Color badgeFg = AppTheme.textSecondary;
    Color textColor = AppTheme.textPrimary;
    IconData? trailingIcon;
    Color? trailingColor;

    if (isSubmitted) {
      if (isCorrectOption) {
        bgColor = AppTheme.successSoft.withValues(alpha: 0.55);
        borderColor = AppTheme.success;
        badgeBg = AppTheme.success;
        badgeFg = Colors.white;
        trailingIcon = Icons.check_circle_rounded;
        trailingColor = AppTheme.success;
      } else if (isSelected) {
        bgColor = AppTheme.errorSoft.withValues(alpha: 0.6);
        borderColor = AppTheme.error;
        badgeBg = AppTheme.error;
        badgeFg = Colors.white;
        trailingIcon = Icons.cancel_rounded;
        trailingColor = AppTheme.error;
      } else {
        bgColor = AppTheme.surface.withValues(alpha: 0.7);
        textColor = AppTheme.textMuted;
      }
    } else if (isSelected) {
      bgColor = AppTheme.surfaceTint;
      borderColor = AppTheme.primary;
      badgeBg = AppTheme.primary;
      badgeFg = Colors.white;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isSubmitted ? null : onTap,
          borderRadius: BorderRadius.circular(16),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            constraints: const BoxConstraints(minHeight: 58),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: borderColor,
                width: (isSelected || (isSubmitted && isCorrectOption)) ? 1.8 : 1.1,
              ),
            ),
            child: Row(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: badgeBg,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    letter,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: badgeFg,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FormattedText(
                    text,
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                      color: textColor,
                      height: 1.38,
                    ),
                  ),
                ),
                if (trailingIcon != null) ...[
                  const SizedBox(width: 10),
                  Icon(trailingIcon, color: trailingColor, size: 22),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
