import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../models/parsed_document.dart';
import '../models/course_structure.dart';
import '../models/keyword_data.dart';
import '../engines/extractor.dart';
import '../engines/analyzer.dart';
import '../engines/structure_builder.dart';

/// Holds all app state and drives the parsing pipeline.
class AppState extends ChangeNotifier {
  // Picked files
  List<PickedFile> files = [];

  // Parsed results
  List<ParsedDocument> parsed = [];

  // Analysis
  List<KeywordEntry> keywords = [];
  ChapterKeywordMatrix? distribution;
  DocumentMetadata? metadata;

  // Course
  Course? course;

  // Activity log
  List<ActivityEntry> activity = [];

  // Progress
  int currentStep = 0; // 0=idle, 1=extracting, 2=analyzing, 3=building, 4=done
  String progressMessage = '';

  bool get hasData => parsed.isNotEmpty;
  bool get hasCourse => course != null;

  // Counter for pasted text entries
  int _pasteCount = 0;

  void addFile(String name, String? textContent, Uint8List? bytes, int size) {
    if (files.any((f) => f.name == name)) return;
    files.add(PickedFile(name: name, textContent: textContent, bytes: bytes, size: size));
    notifyListeners();
  }

  /// Add pasted text as a virtual TXT file.
  void addPastedText(String text) {
    _pasteCount++;
    final name = 'pasted_text_$_pasteCount.txt';
    files.add(PickedFile(name: name, textContent: text, bytes: null, size: text.length));
    addActivity('Added pasted text as $name');
    notifyListeners();
  }

  void removeFile(int index) {
    files.removeAt(index);
    notifyListeners();
  }

  void clearFiles() {
    files.clear();
    notifyListeners();
  }

  void addActivity(String text) {
    activity.insert(0, ActivityEntry(text: text, time: DateTime.now()));
    if (activity.length > 20) activity.removeLast();
    notifyListeners();
  }

  /// Run the full parsing pipeline.
  Future<void> runPipeline() async {
    // Step 1: Extract
    currentStep = 1;
    progressMessage = 'Extracting text from files…';
    notifyListeners();
    parsed.clear();

    for (final file in files) {
      progressMessage = 'Extracting: ${file.name}';
      notifyListeners();
      await Future.delayed(const Duration(milliseconds: 200));

      ParsedDocument doc;
      final ext = file.name.split('.').last.toLowerCase();
      if (ext == 'md' || ext == 'markdown') {
        doc = Extractor.extractMarkdown(file.textContent ?? '', file.name);
      } else if (ext == 'pdf') {
        doc = Extractor.extractPdf(file.bytes ?? Uint8List(0), file.name);
      } else {
        doc = Extractor.extractTxt(file.textContent ?? '', file.name);
      }
      parsed.add(doc);
    }

    // Step 2: Analyze
    currentStep = 2;
    progressMessage = 'Analyzing keywords…';
    notifyListeners();
    await Future.delayed(const Duration(milliseconds: 300));

    final allText = parsed.map((p) => p.raw).join('\n\n');
    final allSections = parsed.expand((p) => p.sections).toList();

    keywords = Analyzer.identifyKeywords(allText);
    distribution = Analyzer.chapterKeywordDistribution(allSections, keywords);

    final mergedParsed = ParsedDocument(
      raw: allText,
      lines: allText.split('\n'),
      headings: parsed.expand((p) => p.headings).toList(),
      sections: allSections,
      fileName: 'merged',
      fileType: 'merged',
    );
    metadata = Analyzer.extractMetadata(mergedParsed);

    // Step 3: Build structure
    currentStep = 3;
    progressMessage = 'Building course structure…';
    notifyListeners();
    await Future.delayed(const Duration(milliseconds: 300));

    course = StructureBuilder.buildCourseStructure(mergedParsed, keywords);

    // Done
    currentStep = 4;
    progressMessage = 'All steps complete!';
    notifyListeners();

    addActivity('Parsed ${files.length} file(s): ${files.map((f) => f.name).join(', ')}');
    addActivity('Found ${keywords.length} keywords, built ${course!.chapters.length} chapters');
  }

  void resetPipeline() {
    currentStep = 0;
    progressMessage = '';
    notifyListeners();
  }

  // Structure editing
  void updateCourseTitle(String title) {
    course?.title = title;
    notifyListeners();
  }

  void updateChapterTitle(String chapterId, String title) {
    final ch = course?.chapters.firstWhere((c) => c.id == chapterId);
    if (ch != null) { ch.title = title; notifyListeners(); }
  }

  void updateLessonTitle(String chapterId, String lessonId, String title) {
    final ch = course?.chapters.firstWhere((c) => c.id == chapterId);
    final l = ch?.lessons.firstWhere((l) => l.id == lessonId);
    if (l != null) { l.title = title; notifyListeners(); }
  }

  void updateLessonContent(String chapterId, String lessonId, String content) {
    final ch = course?.chapters.firstWhere((c) => c.id == chapterId);
    final l = ch?.lessons.firstWhere((l) => l.id == lessonId);
    if (l != null) {
      l.content = content;
      l.wordCount = content.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;
      notifyListeners();
    }
  }

  void addChapter() {
    final id = 'ch_${DateTime.now().millisecondsSinceEpoch}';
    course?.chapters.add(Chapter(id: id, title: 'New Chapter', lessons: [
      Lesson(id: '${id}_l', title: 'New Lesson'),
    ]));
    notifyListeners();
  }

  void removeChapter(String chapterId) {
    course?.chapters.removeWhere((c) => c.id == chapterId);
    notifyListeners();
  }

  void addLesson(String chapterId) {
    final ch = course?.chapters.firstWhere((c) => c.id == chapterId);
    ch?.lessons.add(Lesson(id: 'l_${DateTime.now().millisecondsSinceEpoch}', title: 'New Lesson'));
    notifyListeners();
  }

  void removeLesson(String chapterId, String lessonId) {
    final ch = course?.chapters.firstWhere((c) => c.id == chapterId);
    ch?.lessons.removeWhere((l) => l.id == lessonId);
    notifyListeners();
  }
}

class PickedFile {
  final String name;
  final String? textContent;
  final Uint8List? bytes;
  final int size;

  PickedFile({required this.name, this.textContent, this.bytes, required this.size});

  String get type {
    final ext = name.split('.').last.toLowerCase();
    if (ext == 'md' || ext == 'markdown') return 'md';
    if (ext == 'pdf') return 'pdf';
    return 'txt';
  }
}

class ActivityEntry {
  final String text;
  final DateTime time;

  ActivityEntry({required this.text, required this.time});
}
