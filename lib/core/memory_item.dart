class MemoryItem {
  final String text;
  final DateTime createdAt;
  final List<double> embedding;

  MemoryItem({
    required this.text,
    required this.createdAt,
    required this.embedding,
  });

  Map<String, dynamic> toJson() => {
    'text': text,
    'createdAt': createdAt.toIso8601String(),
    'embedding': embedding,
  };

  /// 🔥 SAFE FROM OLD DATA
  factory MemoryItem.fromJson(
      Map<String, dynamic> json,
      List<double> regeneratedEmbedding,
      ) {
    final rawEmbedding = json['embedding'];

    return MemoryItem(
      text: json['text'],
      createdAt: DateTime.parse(json['createdAt']),
      embedding: rawEmbedding == null
          ? regeneratedEmbedding
          : (rawEmbedding as List)
          .map((e) => (e as num).toDouble())
          .toList(),
    );
  }
}
