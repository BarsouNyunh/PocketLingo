import 'dart:math';
import 'package:flutter/material.dart';
import '../models/question_model.dart';
import '../theme/app_theme.dart';

class DragDropSentenceWidget extends StatefulWidget {
  final Question question;
  final List<String> currentWords;
  final bool isSubmitted;
  final ValueChanged<List<String>> onWordsChanged;

  const DragDropSentenceWidget({
    super.key,
    required this.question,
    required this.currentWords,
    required this.isSubmitted,
    required this.onWordsChanged,
  });

  @override
  State<DragDropSentenceWidget> createState() => _DragDropSentenceWidgetState();
}

class _DragDropSentenceWidgetState extends State<DragDropSentenceWidget> {
  late List<String> _shuffledTokens;
  late List<int> _selectedIndices;

  @override
  void initState() {
    super.initState();
    _initTokens();
  }

  @override
  void didUpdateWidget(covariant DragDropSentenceWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.question.id != widget.question.id) {
      _initTokens();
    } else if (widget.currentWords.isEmpty && _selectedIndices.isNotEmpty) {
      _selectedIndices = [];
    }
  }

  void _initTokens() {
    _shuffledTokens = List<String>.from(widget.question.words);
    if (_shuffledTokens.length > 1) {
      final rand = Random(widget.question.id.hashCode);
      _shuffledTokens.shuffle(rand);
      if (_shuffledTokens.join(' ') == widget.question.words.join(' ')) {
        _shuffledTokens.shuffle(Random(widget.question.id.hashCode + 7));
      }
    }
    _selectedIndices = [];
  }

  void _emitWords() {
    widget.onWordsChanged(
      _selectedIndices.map((i) => _shuffledTokens[i]).toList(),
    );
  }

  void _selectFromBank(int tokenIndex) {
    if (widget.isSubmitted || _selectedIndices.contains(tokenIndex)) return;
    setState(() {
      _selectedIndices.add(tokenIndex);
    });
    _emitWords();
  }

  void _removeFromAnswer(int position) {
    if (widget.isSubmitted) return;
    setState(() {
      _selectedIndices.removeAt(position);
    });
    _emitWords();
  }

  void _clearAll() {
    if (widget.isSubmitted || _selectedIndices.isEmpty) return;
    setState(() {
      _selectedIndices.clear();
    });
    _emitWords();
  }

  @override
  Widget build(BuildContext context) {
    final bool isCorrect = widget.isSubmitted &&
        _selectedIndices.map((i) => _shuffledTokens[i]).join(' ') ==
            widget.question.correctSentence;

    final Color trayBg = widget.isSubmitted
        ? (isCorrect
            ? AppTheme.successSoft.withValues(alpha: 0.45)
            : AppTheme.errorSoft.withValues(alpha: 0.45))
        : AppTheme.surface;
    final Color trayBorder = widget.isSubmitted
        ? (isCorrect ? AppTheme.success : AppTheme.error)
        : (_selectedIndices.isNotEmpty
            ? AppTheme.primary.withValues(alpha: 0.45)
            : AppTheme.border);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Answer Tray
        AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          constraints: const BoxConstraints(minHeight: 132),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: trayBg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: trayBorder,
              width: widget.isSubmitted ? 1.8 : 1.2,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.sort_by_alpha_rounded,
                        size: 16,
                        color: widget.isSubmitted
                            ? (isCorrect ? AppTheme.success : AppTheme.error)
                            : AppTheme.primary,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Votre phrase',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: widget.isSubmitted
                              ? (isCorrect ? AppTheme.success : AppTheme.error)
                              : AppTheme.textMuted,
                        ),
                      ),
                    ],
                  ),
                  if (!widget.isSubmitted && _selectedIndices.isNotEmpty)
                    InkWell(
                      onTap: _clearAll,
                      borderRadius: BorderRadius.circular(8),
                      child: const Padding(
                        padding:
                            EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.refresh_rounded,
                              size: 15,
                              color: AppTheme.textSecondary,
                            ),
                            SizedBox(width: 4),
                            Text(
                              'Effacer',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              if (_selectedIndices.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 22),
                  child: Center(
                    child: Text(
                      'Touchez les mots ci-dessous dans le bon ordre',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppTheme.textMuted,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                )
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 10,
                  children: List.generate(_selectedIndices.length, (pos) {
                    final token = _shuffledTokens[_selectedIndices[pos]];
                    return _WordTile(
                      word: token,
                      isPlaced: true,
                      isSubmitted: widget.isSubmitted,
                      isCorrect: isCorrect,
                      onTap: () => _removeFromAnswer(pos),
                    );
                  }),
                ),
            ],
          ),
        ),

        if (widget.isSubmitted && !isCorrect) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppTheme.successSoft.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppTheme.successBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Phrase attendue :',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.success,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.question.correctSentence ?? '',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],

        const SizedBox(height: 22),
        const Text(
          'Mots disponibles',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppTheme.textMuted,
          ),
        ),
        const SizedBox(height: 12),

        Wrap(
          spacing: 8,
          runSpacing: 10,
          children: List.generate(_shuffledTokens.length, (i) {
            final bool isUsed = _selectedIndices.contains(i);
            final String token = _shuffledTokens[i];
            if (isUsed) {
              return Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceSubtle,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.border),
                ),
                child: Text(
                  token,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Colors.transparent,
                  ),
                ),
              );
            }
            return _WordTile(
              word: token,
              isPlaced: false,
              isSubmitted: widget.isSubmitted,
              onTap: () => _selectFromBank(i),
            );
          }),
        ),
      ],
    );
  }
}

class _WordTile extends StatelessWidget {
  final String word;
  final bool isPlaced;
  final bool isSubmitted;
  final bool isCorrect;
  final VoidCallback onTap;

  const _WordTile({
    required this.word,
    required this.isPlaced,
    required this.isSubmitted,
    this.isCorrect = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Color bg = AppTheme.surface;
    Color border = AppTheme.borderStrong;
    Color fg = AppTheme.textPrimary;

    if (isPlaced) {
      if (isSubmitted) {
        bg = isCorrect ? AppTheme.success : AppTheme.error;
        border = bg;
        fg = Colors.white;
      } else {
        bg = AppTheme.surfaceTint;
        border = AppTheme.primary;
        fg = AppTheme.primaryDark;
      }
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: isSubmitted ? null : onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: border, width: isPlaced ? 1.5 : 1.1),
          ),
          child: Text(
            word,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: fg,
            ),
          ),
        ),
      ),
    );
  }
}
