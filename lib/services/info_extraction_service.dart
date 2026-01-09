class InfoExtractionService {
  /// Very lightweight rule-based extractor (offline-safe)
  /// Can later be replaced by ML-based extractor
  static String extract(String text) {
    final lower = text.toLowerCase();

    // Remove common command phrases
    final patterns = [
      'store',
      'remember',
      'save',
      'please',
      'can you',
      'for me',
    ];

    String cleaned = lower;
    for (final p in patterns) {
      cleaned = cleaned.replaceAll(p, '');
    }

    cleaned = cleaned.replaceAll(RegExp(r'\s+'), ' ').trim();

    // Capitalize for readability
    return cleaned.isNotEmpty
        ? cleaned[0].toUpperCase() + cleaned.substring(1)
        : text;
  }
}
