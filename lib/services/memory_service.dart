import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/memory_item.dart';
import '../core/similarity.dart';
import 'embedding_service.dart';

class MemoryService {
  static final MemoryService _instance = MemoryService._internal();
  factory MemoryService() => _instance;
  MemoryService._internal();

  static const String _key = 'stored_memories';
  late SharedPreferences _prefs;

  final _embedder = EmbeddingService();

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  Future<void> store(String text) async {
    final memories = await _getAll();

    final embedding = _embedder.embed(text);

    memories.add(
      MemoryItem(
        text: text,
        createdAt: DateTime.now(),
        embedding: embedding,
      ),
    );

    await _saveAll(memories);
  }

  /// 🔥 Semantic recall
  Future<MemoryItem?> semanticRecall(String query) async {
    final memories = await _getAll();
    if (memories.isEmpty) return null;

    final queryEmbedding = _embedder.embed(query);

    double bestScore = 0.0;
    MemoryItem? bestMatch;

    for (final item in memories) {
      final score =
      cosineSimilarity(queryEmbedding, item.embedding);
      if (score > bestScore) {
        bestScore = score;
        bestMatch = item;
      }
    }

    // 🔥 STRICT semantic threshold
    if (bestScore < 0.5) {
      return null;
    }

    return bestMatch;
  }


  Future<List<MemoryItem>> _getAll() async {
    final raw = _prefs.getString(_key);
    if (raw == null) return [];

    final List decoded = jsonDecode(raw);
    final List<MemoryItem> items = [];

    for (final e in decoded) {
      final text = e['text'];

      // 🔥 Regenerate embedding if missing
      final embedding = _embedder.embed(text);

      items.add(
        MemoryItem.fromJson(
          Map<String, dynamic>.from(e),
          embedding,
        ),
      );
    }

    return items;
  }


  Future<void> _saveAll(List<MemoryItem> memories) async {
    await _prefs.setString(
      _key,
      jsonEncode(memories.map((e) => e.toJson()).toList()),
    );
  }
}
