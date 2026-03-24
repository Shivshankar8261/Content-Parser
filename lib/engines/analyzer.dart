import '../models/parsed_document.dart';
import '../models/keyword_data.dart';

/// Keyword analysis engine.
class Analyzer {
  static const _stopWords = <String>{
    'a','an','the','and','or','but','in','on','at','to','for','of','with','by',
    'from','as','is','was','are','were','be','been','being','have','has','had',
    'do','does','did','will','would','could','should','shall','may','might',
    'can','must','need','this','that','these','those','it','its','i','me','my',
    'we','our','you','your','he','him','his','she','her','they','them','their',
    'what','which','who','whom','when','where','why','how','all','each','every',
    'both','few','more','most','other','some','such','no','nor','not','only',
    'own','same','so','than','too','very','just','about','above','after',
    'again','against','am','any','because','before','below','between','during',
    'further','here','into','out','over','then','there','through','under',
    'until','up','while','also','if','else','once','well','get','got',
    'much','many','still','new','old','one','two','three','make','like',
    'even','back','see','way','say','go','take','come','use',
    'know','want','look','think','etc','however','therefore',
    'thus','hence','since','although','though','yet','per','via',
  };

  /// Identify keywords from text, sorted by frequency.
  static List<KeywordEntry> identifyKeywords(String text, {int max = 50}) {
    final words = text
        .toLowerCase()
        .replaceAll(RegExp(r"[^a-z0-9\s'-]"), ' ')
        .split(RegExp(r'\s+'))
        .where((w) => w.length > 2 && !_stopWords.contains(w) && !RegExp(r'^\d+$').hasMatch(w))
        .toList();

    final freq = <String, int>{};
    for (final w in words) {
      freq[w] = (freq[w] ?? 0) + 1;
    }

    final entries = freq.entries
        .map((e) => KeywordEntry(word: e.key, count: e.value))
        .toList()
      ..sort((a, b) => b.count.compareTo(a.count));

    return entries.take(max).toList();
  }

  /// Build chapter × keyword distribution matrix.
  static ChapterKeywordMatrix chapterKeywordDistribution(
      List<DocumentSection> sections, List<KeywordEntry> keywords) {
    final topKw = keywords.take(15).map((k) => k.word).toList();
    final matrix = <ChapterKeywordRow>[];

    for (final section in sections) {
      final text = section.content.toLowerCase();
      final counts = <String, int>{};
      for (final kw in topKw) {
        counts[kw] = RegExp('\\b${RegExp.escape(kw)}\\b', caseSensitive: false)
            .allMatches(text)
            .length;
      }
      matrix.add(ChapterKeywordRow(chapter: section.heading, counts: counts));
    }

    return ChapterKeywordMatrix(keywords: topKw, matrix: matrix);
  }

  /// Extract document metadata.
  static DocumentMetadata extractMetadata(ParsedDocument parsed) {
    final wordCount = parsed.raw.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;
    final title = parsed.headings.isNotEmpty ? parsed.headings.first.text : 'Untitled Document';
    final readTime = '${(wordCount / 200).ceil()} min';

    return DocumentMetadata(
      title: title,
      wordCount: wordCount,
      headingCount: parsed.headings.length,
      lineCount: parsed.lines.length,
      estimatedChapters: parsed.sections.where((s) => s.level <= 2).length,
      estimatedReadTime: readTime,
    );
  }
}
