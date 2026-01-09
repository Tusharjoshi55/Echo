import 'dart:convert';
import 'package:flutter/services.dart';

class BertTokenizer {
  final Map<String, int> _vocab;
  final int maxLen;

  static const String clsToken = "[CLS]";
  static const String sepToken = "[SEP]";
  static const String padToken = "[PAD]";
  static const String unkToken = "[UNK]";

  BertTokenizer(this._vocab, {this.maxLen = 128});

  static Future<BertTokenizer> fromAsset(
      String vocabPath, {
        int maxLen = 128,
      }) async {
    final vocabData = await rootBundle.loadString(vocabPath);
    final lines = const LineSplitter().convert(vocabData);

    final vocab = <String, int>{};
    for (int i = 0; i < lines.length; i++) {
      vocab[lines[i]] = i;
    }

    return BertTokenizer(vocab, maxLen: maxLen);
  }

  /// Main API
  List<int> tokenize(String text) {
    final tokens = <int>[];

    // [CLS]
    tokens.add(_vocab[clsToken]!);

    final words = _basicTokenize(text);
    for (final word in words) {
      tokens.addAll(_wordPieceTokenize(word));
    }

    // [SEP]
    tokens.add(_vocab[sepToken]!);

    // Pad / truncate
    if (tokens.length > maxLen) {
      return tokens.sublist(0, maxLen);
    }

    while (tokens.length < maxLen) {
      tokens.add(_vocab[padToken]!);
    }

    return tokens;
  }

  /// Basic cleanup
  List<String> _basicTokenize(String text) {
    return text
        .toLowerCase()
        .replaceAll(RegExp(r"[^\w\s]"), "")
        .split(RegExp(r"\s+"))
        .where((e) => e.isNotEmpty)
        .toList();
  }

  /// WordPiece tokenizer
  List<int> _wordPieceTokenize(String word) {
    if (_vocab.containsKey(word)) {
      return [_vocab[word]!];
    }

    final chars = word.split("");
    final subTokens = <int>[];
    int start = 0;

    while (start < chars.length) {
      int end = chars.length;
      String? current;

      while (start < end) {
        final substr = chars.sublist(start, end).join();
        final candidate = start == 0 ? substr : "##$substr";

        if (_vocab.containsKey(candidate)) {
          current = candidate;
          break;
        }
        end--;
      }

      if (current == null) {
        return [_vocab[unkToken]!];
      }

      subTokens.add(_vocab[current]!);
      start = end;
    }

    return subTokens;
  }
}
