import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class TopicProgress {
  final List<String> orderIds;
  final int currentIndex;
  final Map<String, bool> answers;
  final bool isCompleted;

  const TopicProgress({
    required this.orderIds,
    required this.currentIndex,
    required this.answers,
    required this.isCompleted,
  });

  int get answeredCount => answers.length;
  int get correctCount => answers.values.where((v) => v).length;

  Map<String, dynamic> toJson() => {
        'orderIds': orderIds,
        'currentIndex': currentIndex,
        'answers': answers,
        'isCompleted': isCompleted,
      };

  factory TopicProgress.fromJson(Map<String, dynamic> json) {
    final rawAnswers = json['answers'] as Map<String, dynamic>? ?? {};
    return TopicProgress(
      orderIds: (json['orderIds'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      currentIndex: (json['currentIndex'] as num?)?.toInt() ?? 0,
      answers: rawAnswers.map((k, v) => MapEntry(k, v == true)),
      isCompleted: json['isCompleted'] == true,
    );
  }
}

class ProgressService {
  static const String _prefix = 'pocketlingo_progress_v1_';

  static String scopeKeyFor(String categoryId, {String? subcategoryId}) {
    return subcategoryId != null ? 'sub_$subcategoryId' : 'cat_$categoryId';
  }

  Future<Map<String, TopicProgress>> loadAll() async {
    final prefs = await SharedPreferences.getInstance();
    final Map<String, TopicProgress> result = {};
    for (final key in prefs.getKeys()) {
      if (!key.startsWith(_prefix)) continue;
      final scopeKey = key.substring(_prefix.length);
      final raw = prefs.getString(key);
      if (raw == null || raw.isEmpty) continue;
      try {
        result[scopeKey] =
            TopicProgress.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      } catch (_) {
        // Ignore corrupted progress entry
      }
    }
    return result;
  }

  Future<void> save(String scopeKey, TopicProgress progress) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('$_prefix$scopeKey', jsonEncode(progress.toJson()));
  }

  Future<void> clear(String scopeKey) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('$_prefix$scopeKey');
  }
}
