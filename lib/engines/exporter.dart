import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/course_structure.dart';

/// Export engine for JSON, CSV, and Text summary.
class Exporter {
  /// Export course as formatted JSON string.
  static String toJson(Course course) {
    return const JsonEncoder.withIndent('  ').convert(course.toJson());
  }

  /// Export course as CSV.
  static String toCsv(Course course) {
    final buf = StringBuffer();
    buf.writeln('Course,Chapter,Lesson,Keywords,WordCount');
    for (final ch in course.chapters) {
      for (final l in ch.lessons) {
        buf.writeln('${_csvEscape(course.title)},${_csvEscape(ch.title)},${_csvEscape(l.title)},${_csvEscape(l.keywords.join('; '))},${l.wordCount}');
      }
    }
    return buf.toString();
  }

  /// Export course as human-readable text summary.
  static String toTextSummary(Course course) {
    final buf = StringBuffer();
    buf.writeln('COURSE: ${course.title}');
    buf.writeln('${'=' * 60}\n');

    int chNum = 0;
    for (final ch in course.chapters) {
      chNum++;
      buf.writeln('Chapter $chNum: ${ch.title}');
      buf.writeln('${'-' * 40}');
      int lNum = 0;
      for (final l in ch.lessons) {
        lNum++;
        buf.writeln('  $chNum.$lNum ${l.title}');
        if (l.keywords.isNotEmpty) {
          buf.writeln('       Keywords: ${l.keywords.join(', ')}');
        }
        buf.writeln('       Words: ${l.wordCount}');
      }
      buf.writeln();
    }

    final totalLessons = course.chapters.fold<int>(0, (s, c) => s + c.lessons.length);
    final totalWords = course.chapters.fold<int>(0, (s, c) => s + c.lessons.fold<int>(0, (ss, l) => ss + l.wordCount));
    buf.writeln('${'=' * 60}');
    buf.writeln('Summary: ${course.chapters.length} chapters, $totalLessons lessons, $totalWords total words');
    return buf.toString();
  }

  /// Share a file using the native share sheet.
  static Future<void> shareFile(String content, String filename, String mimeType) async {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/$filename');
    await file.writeAsString(content);
    await Share.shareXFiles([XFile(file.path, mimeType: mimeType)]);
  }

  static String _csvEscape(String s) {
    if (s.contains(',') || s.contains('"') || s.contains('\n')) {
      return '"${s.replaceAll('"', '""')}"';
    }
    return s;
  }
}
