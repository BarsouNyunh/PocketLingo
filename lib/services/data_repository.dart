import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import '../models/question_model.dart';

class DataRepositoryResult {
  final List<Category> categories;
  final List<Question> questions;
  final String source; // "cache", "remote", "asset"
  final bool isSyncing;

  const DataRepositoryResult({
    required this.categories,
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

  static const String cacheFileName = 'pocketlingo_database_v1.json';

  Future<File> _getLocalCacheFile() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/$cacheFileName');
  }

  /// Load data with 3-tier fallback strategy:
  /// 1. Disk Cache
  /// 2. APK Asset Fallback
  /// 3. Silent HTTP Sync in background
  Future<DataRepositoryResult> loadData() async {
    List<Category> categories = [];
    List<Question> questions = [];
    String source = 'asset';

    try {
      final cacheFile = await _getLocalCacheFile();

      // Tier 1: Check Local Disk Cache
      if (await cacheFile.exists()) {
        try {
          final String cacheContent = await cacheFile.readAsString();
          final data = jsonDecode(cacheContent) as Map<String, dynamic>;
          categories = _parseCategories(data);
          questions = _parseQuestions(data);
          source = 'cache';
        } catch (e) {
          debugPrint('Error reading local cache: $e');
        }
      }

      // Tier 2: Fallback to bundled APK asset if cache is empty
      if (categories.isEmpty || questions.isEmpty) {
        final ByteData byteData =
            await rootBundle.load('assets/data/database.json');
        final String assetContent =
            utf8.decode(byteData.buffer.asUint8List());
        final data = jsonDecode(assetContent) as Map<String, dynamic>;
        categories = _parseCategories(data);
        questions = _parseQuestions(data);
        source = 'asset';
      }
    } catch (e) {
      debugPrint('Error loading initial data: $e');
    }

    return DataRepositoryResult(
      categories: categories,
      questions: questions,
      source: source,
    );
  }

  /// Sync latest data from Vercel Notion API in background
  Future<DataRepositoryResult?> syncRemoteData() async {
    try {
      final response = await http
          .get(Uri.parse(remoteDatabaseUrl))
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final String jsonString = utf8.decode(response.bodyBytes);
        final data = jsonDecode(jsonString) as Map<String, dynamic>;

        final categories = _parseCategories(data);
        final questions = _parseQuestions(data);

        if (categories.isNotEmpty && questions.isNotEmpty) {
          // Save to local disk cache for 100% offline access
          final cacheFile = await _getLocalCacheFile();
          await cacheFile.writeAsString(jsonString, encoding: utf8);

          return DataRepositoryResult(
            categories: categories,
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

  List<Question> _parseQuestions(Map<String, dynamic> data) {
    if (data['questions'] == null) return [];
    return (data['questions'] as List)
        .map((e) => Question.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
