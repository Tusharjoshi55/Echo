import '../core/intent.dart';
import '../core/intent_examples.dart';
import '../core/similarity.dart';
import 'embedding_service.dart';

class IntentService {
  static final IntentService _instance = IntentService._internal();
  factory IntentService() => _instance;
  IntentService._internal();

  final EmbeddingService _embedder = EmbeddingService();

  /// Cached intent embeddings
  final Map<IntentType, List<List<double>>> _intentVectors = {};

  /// Initialize intent embeddings once
  Future<void> init() async {
    for (final entry in intentExamples.entries) {
      _intentVectors[entry.key] =
          entry.value.map((e) => _embedder.embed(e)).toList();
    }
  }

  /// 🧠 Brain-style intent detection
  IntentType detectIntent(String text) {
    final lower = text.toLowerCase().trim();

    // 🔴 RULE 1: Questions → RECALL
    if (_isQuestion(lower)) {
      return IntentType.recall;
    }

    // 🔴 RULE 2: Explicit reminder command
    if (_containsAny(lower, [
      'remind me',
      'set a reminder',
      'notify me',
    ])) {
      return IntentType.remind;
    }

    // 🔴 RULE 3: Explicit store command
    if (_containsAny(lower, [
      'store',
      'remember',
      'save',
    ])) {
      return IntentType.store;
    }

    // 🔴 RULE 4: Semantic fallback (MiniLM)
    return _semanticDetect(text);
  }

  /// Semantic similarity fallback
  IntentType _semanticDetect(String text) {
    final inputVector = _embedder.embed(text);

    double bestScore = 0.0;
    IntentType bestIntent = IntentType.unknown;

    for (final entry in _intentVectors.entries) {
      for (final intentVector in entry.value) {
        final score = cosineSimilarity(inputVector, intentVector);
        if (score > bestScore) {
          bestScore = score;
          bestIntent = entry.key;
        }
      }
    }

    return bestScore >= 0.45 ? bestIntent : IntentType.unknown;
  }

  /// Helper: question detection
  bool _isQuestion(String text) {
    return text.startsWith('what') ||
        text.startsWith('when') ||
        text.startsWith('which') ||
        text.startsWith('where');
  }

  /// Helper: keyword matching
  bool _containsAny(String text, List<String> patterns) {
    for (final p in patterns) {
      if (text.contains(p)) return true;
    }
    return false;
  }
}
