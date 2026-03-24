/// Data models for keyword analysis.

class KeywordEntry {
  final String word;
  final int count;

  KeywordEntry({required this.word, required this.count});
}

class ChapterKeywordRow {
  final String chapter;
  final Map<String, int> counts;

  ChapterKeywordRow({required this.chapter, required this.counts});
}

class ChapterKeywordMatrix {
  final List<String> keywords;
  final List<ChapterKeywordRow> matrix;

  ChapterKeywordMatrix({required this.keywords, required this.matrix});
}
