/// Data models for parsed documents.

class DocumentHeading {
  final String text;
  final int level;
  final int lineIndex;

  DocumentHeading({required this.text, required this.level, this.lineIndex = 0});
}

class DocumentSection {
  String heading;
  final int level;
  String content;
  final int startLine;

  DocumentSection({
    required this.heading,
    required this.level,
    required this.content,
    this.startLine = 0,
  });
}

class DocumentMetadata {
  final String title;
  final int wordCount;
  final int headingCount;
  final int lineCount;
  final int estimatedChapters;
  final String estimatedReadTime;

  DocumentMetadata({
    required this.title,
    required this.wordCount,
    required this.headingCount,
    required this.lineCount,
    required this.estimatedChapters,
    required this.estimatedReadTime,
  });
}

class ParsedDocument {
  final String raw;
  final List<String> lines;
  final List<DocumentHeading> headings;
  final List<DocumentSection> sections;
  final String fileName;
  final String fileType;
  final bool pdfError;

  ParsedDocument({
    required this.raw,
    required this.lines,
    required this.headings,
    required this.sections,
    required this.fileName,
    required this.fileType,
    this.pdfError = false,
  });
}
