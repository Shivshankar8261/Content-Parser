import 'dart:typed_data';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import '../models/parsed_document.dart';

/// Text extraction engine for TXT, Markdown, and PDF files.
class Extractor {
  /// Extract from a TXT file.
  static ParsedDocument extractTxt(String text, String fileName) {
    final lines = text.split('\n');
    final headings = <DocumentHeading>[];
    final sections = <DocumentSection>[];
    DocumentSection? current;

    for (int i = 0; i < lines.length; i++) {
      final line = lines[i].trim();
      if (_isHeadingTxt(line, i, lines)) {
        if (current != null) sections.add(current);
        final level = _guessLevel(line, i, lines);
        headings.add(DocumentHeading(text: line, level: level, lineIndex: i));
        current = DocumentSection(heading: line, level: level, content: '', startLine: i);
      } else if (current != null) {
        current.content += '$line\n';
      } else {
        current = DocumentSection(heading: '(Introduction)', level: 1, content: '$line\n', startLine: 0);
      }
    }
    if (current != null) sections.add(current);
    if (sections.isEmpty) {
      sections.add(DocumentSection(heading: 'Document', level: 1, content: text));
    }
    return ParsedDocument(raw: text, lines: lines, headings: headings, sections: sections, fileName: fileName, fileType: 'txt');
  }

  /// Extract from a Markdown file.
  static ParsedDocument extractMarkdown(String text, String fileName) {
    final lines = text.split('\n');
    final headings = <DocumentHeading>[];
    final sections = <DocumentSection>[];
    DocumentSection? current;

    for (int i = 0; i < lines.length; i++) {
      final line = lines[i];
      final trimmed = line.trim();
      final match = RegExp(r'^(#{1,6})\s+(.+)$').firstMatch(trimmed);
      if (match != null) {
        if (current != null) sections.add(current);
        final level = match.group(1)!.length;
        final heading = match.group(2)!.trim();
        headings.add(DocumentHeading(text: heading, level: level, lineIndex: i));
        current = DocumentSection(heading: heading, level: level, content: '', startLine: i);
      } else {
        if (current != null) {
          current.content += '$trimmed\n';
        } else {
          current = DocumentSection(heading: '(Introduction)', level: 1, content: '$trimmed\n');
        }
      }
    }
    if (current != null) sections.add(current);
    if (sections.isEmpty) {
      sections.add(DocumentSection(heading: 'Document', level: 1, content: text));
    }
    return ParsedDocument(raw: text, lines: lines, headings: headings, sections: sections, fileName: fileName, fileType: 'md');
  }

  /// Extract from a PDF file using Syncfusion.
  static ParsedDocument extractPdf(Uint8List bytes, String fileName) {
    try {
      final document = PdfDocument(inputBytes: bytes);
      final extractor = PdfTextExtractor(document);
      final text = extractor.extractText();
      document.dispose();
      if (text.trim().isEmpty) {
        return ParsedDocument(
          raw: '[PDF was empty or could not be read]',
          lines: [], headings: [], sections: [DocumentSection(heading: 'Document', level: 1, content: 'No text extracted from PDF.')],
          fileName: fileName, fileType: 'pdf', pdfError: true,
        );
      }
      return extractTxt(text.trim(), fileName);
    } catch (e) {
      return ParsedDocument(
        raw: '[PDF extraction error: $e]',
        lines: [], headings: [],
        sections: [DocumentSection(heading: 'Document', level: 1, content: 'PDF extraction failed: $e')],
        fileName: fileName, fileType: 'pdf', pdfError: true,
      );
    }
  }

  static bool _isHeadingTxt(String line, int i, List<String> lines) {
    if (line.isEmpty) return false;
    if (line.length >= 3 && line.length <= 100 && line == line.toUpperCase() && RegExp(r'[A-Z]').hasMatch(line)) return true;
    if (i + 1 < lines.length) {
      final next = lines[i + 1].trim();
      if (RegExp(r'^={3,}$').hasMatch(next) || RegExp(r'^-{3,}$').hasMatch(next)) return true;
    }
    if (RegExp(r'^(chapter|section|part|module|unit|lesson)\s+\d', caseSensitive: false).hasMatch(line)) return true;
    if (RegExp(r'^\d+(\.\d+)*[.)]\s+\S').hasMatch(line) && line.length < 80 && !line.endsWith('.')) return true;
    return false;
  }

  static int _guessLevel(String line, int i, List<String> lines) {
    if (RegExp(r'^(chapter|part)\s+\d', caseSensitive: false).hasMatch(line)) return 1;
    if (RegExp(r'^(section|module|unit)\s+\d', caseSensitive: false).hasMatch(line)) return 2;
    if (RegExp(r'^(lesson|topic)\s+\d', caseSensitive: false).hasMatch(line)) return 3;
    if (i + 1 < lines.length && RegExp(r'^={3,}$').hasMatch(lines[i + 1].trim())) return 1;
    if (i + 1 < lines.length && RegExp(r'^-{3,}$').hasMatch(lines[i + 1].trim())) return 2;
    if (line == line.toUpperCase()) return 1;
    if (RegExp(r'^\d+\.\d+').hasMatch(line)) return 2;
    return 1;
  }
}
