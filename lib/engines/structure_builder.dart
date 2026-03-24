import '../models/parsed_document.dart';
import '../models/course_structure.dart';
import '../models/keyword_data.dart';

/// Builds Course → Chapter → Lesson hierarchy from parsed content.
class StructureBuilder {
  static int _uid = 0;
  static String _genId() => 'n${++_uid}_${DateTime.now().millisecondsSinceEpoch}';

  /// Build course structure from parsed document and keywords.
  static Course buildCourseStructure(ParsedDocument parsed, List<KeywordEntry> keywords) {
    final sections = parsed.sections;
    final courseTitle = parsed.headings.isNotEmpty ? parsed.headings.first.text : 'Untitled Course';
    final chapters = <Chapter>[];
    Chapter? current;

    for (final section in sections) {
      if (section.level <= 2) {
        if (current != null) chapters.add(current);
        current = Chapter(id: _genId(), title: section.heading);
        final words = section.content.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;
        if (words > 20) {
          current.lessons.add(_createLesson(section.heading, section.content, keywords));
        }
      } else {
        current ??= Chapter(id: _genId(), title: 'Introduction');
        current.lessons.add(_createLesson(section.heading, section.content, keywords));
      }
    }
    if (current != null) chapters.add(current);

    if (chapters.isEmpty) {
      chapters.add(Chapter(id: _genId(), title: 'Chapter 1', lessons: [
        Lesson(id: _genId(), title: 'Lesson 1', content: parsed.raw,
            keywords: keywords.take(5).map((k) => k.word).toList(),
            wordCount: parsed.raw.split(RegExp(r'\s+')).length),
      ]));
    }

    for (final ch in chapters) {
      if (ch.lessons.isEmpty) {
        ch.lessons.add(Lesson(id: _genId(), title: '${ch.title} — Overview'));
      }
    }

    return Course(id: _genId(), title: courseTitle, chapters: chapters);
  }

  static Lesson _createLesson(String heading, String content, List<KeywordEntry> keywords) {
    final text = content.trim();
    final wordCount = text.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;
    final lower = text.toLowerCase();
    final lessonKw = keywords
        .where((k) => lower.contains(k.word))
        .take(5)
        .map((k) => k.word)
        .toList();

    return Lesson(id: _genId(), title: heading, content: text, keywords: lessonKw, wordCount: wordCount);
  }
}
