import 'dart:math';
import 'package:collection/collection.dart';

double cosineSimilarity(List<double> a, List<double> b) {
  final dot = IterableZip([a, b])
      .map((e) => e[0] * e[1])
      .reduce((x, y) => x + y);

  final normA = sqrt(a.map((e) => e * e).reduce((x, y) => x + y));
  final normB = sqrt(b.map((e) => e * e).reduce((x, y) => x + y));

  return dot / (normA * normB);
}
