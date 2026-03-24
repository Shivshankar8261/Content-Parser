/// Data models for course structure.

class Lesson {
  String id;
  String title;
  String content;
  List<String> keywords;
  int wordCount;

  Lesson({
    required this.id,
    required this.title,
    this.content = '',
    this.keywords = const [],
    this.wordCount = 0,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'content': content,
    'keywords': keywords,
    'wordCount': wordCount,
  };
}

class Chapter {
  String id;
  String title;
  List<Lesson> lessons;

  Chapter({
    required this.id,
    required this.title,
    List<Lesson>? lessons,
  }) : lessons = lessons ?? [];

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'lessons': lessons.map((l) => l.toJson()).toList(),
  };
}

class Course {
  String id;
  String title;
  List<Chapter> chapters;

  Course({
    required this.id,
    required this.title,
    List<Chapter>? chapters,
  }) : chapters = chapters ?? [];

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'chapters': chapters.map((c) => c.toJson()).toList(),
  };
}
