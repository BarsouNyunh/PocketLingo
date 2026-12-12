class SubCategory {
  final String id;
  final String title;
  final String description;
  final String icon;

  const SubCategory({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
  });

  factory SubCategory.fromJson(Map<String, dynamic> json) {
    return SubCategory(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String? ?? '',
      icon: json['icon'] as String? ?? 'bookmark',
    );
  }
}

class Category {
  final String id;
  final String title;
  final String description;
  final String icon;
  final String color;
  final List<SubCategory> subcategories;

  const Category({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    this.subcategories = const [],
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      icon: json['icon'] as String,
      color: json['color'] as String,
      subcategories: (json['subcategories'] as List<dynamic>?)
              ?.map((e) => SubCategory.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );
  }
}

enum QuestionType { qcm, trous, dragDrop }

class Question {
  final String id;
  final String categoryId;
  final String? subcategoryId;
  final QuestionType type;
  final String level; // B1 or B2
  final String textSnippet;
  final String prompt;
  final List<String> options;
  final int? correctAnswerIndex;
  final List<String> words;
  final String? correctSentence;
  final String explanation;

  const Question({
    required this.id,
    required this.categoryId,
    this.subcategoryId,
    required this.type,
    required this.level,
    required this.textSnippet,
    required this.prompt,
    this.options = const [],
    this.correctAnswerIndex,
    this.words = const [],
    this.correctSentence,
    required this.explanation,
  });

  factory Question.fromJson(Map<String, dynamic> json) {
    QuestionType type;
    switch (json['type']) {
      case 'trous':
        type = QuestionType.trous;
        break;
      case 'drag_drop':
        type = QuestionType.dragDrop;
        break;
      case 'qcm':
      default:
        type = QuestionType.qcm;
        break;
    }

    return Question(
      id: json['id'] as String,
      categoryId: json['categoryId'] as String,
      subcategoryId: json['subcategoryId'] as String?,
      type: type,
      level: json['level'] as String? ?? 'B1',
      textSnippet: json['textSnippet'] as String? ?? '',
      prompt: json['prompt'] as String? ?? '',
      options: (json['options'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      correctAnswerIndex: json['correctAnswerIndex'] as int?,
      words: (json['words'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      correctSentence: json['correctSentence'] as String?,
      explanation: json['explanation'] as String? ?? '',
    );
  }
}
