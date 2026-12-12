import 'dart:convert';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/question_model.dart';

class DataRepositoryResult {
  final List<Category> categories;
  final List<Lesson> lessons;
  final List<Question> questions;
  final String source; // "cache", "remote", "asset"
  final bool isSyncing;

  const DataRepositoryResult({
    required this.categories,
    this.lessons = const [],
    required this.questions,
    required this.source,
    this.isSyncing = false,
  });
}

class DataRepository {
  // Remote Notion API endpoint hosted on Vercel
  static const String remoteManifestUrl =
      'https://pocketlingo-notion-api.vercel.app/manifest.json';
  static const String remoteDatabaseUrl =
      'https://pocketlingo-notion-api.vercel.app/data/database.json';

  static const String cacheKey = 'pocketlingo_database_v3';

  /// Load data across Mobile, Web (kIsWeb), and Desktop:
  /// 1. SharedPreferences Cache (localStorage on Web, SharedPreferences on Mobile)
  /// 2. Bundled Asset Fallback
  Future<DataRepositoryResult> loadData() async {
    List<Category> categories = [];
    List<Lesson> lessons = [];
    List<Question> questions = [];
    String source = 'asset';

    try {
      try {
        final prefs = await SharedPreferences.getInstance();
        final String? cacheContent = prefs.getString(cacheKey);

        if (cacheContent != null && cacheContent.isNotEmpty) {
          final data = jsonDecode(cacheContent) as Map<String, dynamic>;
          categories = _parseCategories(data);
          lessons = _parseLessons(data);
          questions = _parseQuestions(data);
          if (categories.isNotEmpty && questions.isNotEmpty) {
            source = 'cache';
          }
        }
      } catch (e) {
        debugPrint('Error reading local cache: $e');
      }

      if (categories.isEmpty || questions.isEmpty) {
        final ByteData byteData =
            await rootBundle.load('assets/data/database.json');
        final String assetContent =
            utf8.decode(byteData.buffer.asUint8List());
        final data = jsonDecode(assetContent) as Map<String, dynamic>;
        categories = _parseCategories(data);
        lessons = _parseLessons(data);
        questions = _parseQuestions(data);
        source = 'asset';
      }
    } catch (e) {
      debugPrint('Error loading initial data: $e');
    }

    return DataRepositoryResult(
      categories: categories,
      lessons: lessons,
      questions: questions,
      source: source,
    );
  }

  /// Sync latest categories, lessons, and questions from Vercel Notion API
  Future<DataRepositoryResult?> syncRemoteData() async {
    try {
      final cacheBuster = DateTime.now().millisecondsSinceEpoch;
      final response = await http
          .get(Uri.parse('$remoteDatabaseUrl?t=$cacheBuster'))
          .timeout(const Duration(seconds: 25));

      if (response.statusCode == 200) {
        final String jsonString = utf8.decode(response.bodyBytes);
        final data = jsonDecode(jsonString) as Map<String, dynamic>;

        final categories = _parseCategories(data);
        final lessons = _parseLessons(data);
        final questions = _parseQuestions(data);

        if (categories.isNotEmpty && questions.isNotEmpty) {
          try {
            final prefs = await SharedPreferences.getInstance();
            await prefs.setString(cacheKey, jsonString);
          } catch (e) {
            debugPrint('Error saving local cache: $e');
          }

          return DataRepositoryResult(
            categories: categories,
            lessons: lessons,
            questions: questions,
            source: 'remote',
          );
        }
      }
    } catch (e) {
      debugPrint('Background sync skipped (offline or network error): $e');
    }
    return null;
  }

  List<Category> _parseCategories(Map<String, dynamic> data) {
    if (data['categories'] == null) return [];
    return (data['categories'] as List)
        .map((e) => Category.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  List<Lesson> _parseLessons(Map<String, dynamic> data) {
    if (data['lessons'] == null) return [];
    final list = (data['lessons'] as List)
        .map((e) => Lesson.fromJson(e as Map<String, dynamic>))
        .toList();
    list.sort((a, b) => a.order.compareTo(b.order));
    return list;
  }

  List<Question> _parseQuestions(Map<String, dynamic> data) {
    if (data['questions'] == null) return [];
    return (data['questions'] as List)
        .map((e) => Question.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
