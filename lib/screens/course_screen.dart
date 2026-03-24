import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../theme.dart';
import '../widgets/common_widgets.dart';
import 'lessons_screen.dart';
import 'report_screen.dart';

class CourseScreen extends StatelessWidget {
  const CourseScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, state, _) {
        if (!state.hasCourse) {
          return SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(40),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.account_tree_rounded, size: 56, color: AppTheme.textMuted),
                  const SizedBox(height: 16),
                  Text('No Course Yet', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  Text('Upload and parse files to build a course structure.', textAlign: TextAlign.center, style: TextStyle(color: AppTheme.textMuted)),
                ]),
              ),
            ),
          );
        }

        final course = state.course!;
        final totalLessons = course.chapters.fold<int>(0, (s, c) => s + c.lessons.length);

        return SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text('Course Structure', style: Theme.of(context).textTheme.headlineLarge),
              const SizedBox(height: 4),
              Text('Tap any title to edit it', style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 24),

              // Course title card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(children: [
                    Icon(Icons.school_rounded, color: AppTheme.accent, size: 24),
                    const SizedBox(width: 12),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => _editTitle(context, course.title, (val) => state.updateCourseTitle(val)),
                        child: Text(course.title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
                      ),
                    ),
                    BadgeChip(label: '$totalLessons lessons', color: AppTheme.success),
                  ]),
                ),
              ),

              // Add Chapter button
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: OutlinedButton.icon(
                  onPressed: () => state.addChapter(),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Add Chapter'),
                ),
              ),

              // Chapters
              ...course.chapters.asMap().entries.map((entry) {
                final ch = entry.value;
                return _buildChapter(context, state, ch);
              }),

              // Bottom buttons
              const SizedBox(height: 16),
              Row(children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LessonsScreen())),
                    icon: const Icon(Icons.list_alt_rounded, size: 18),
                    label: const Text('Lesson Details'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ReportScreen())),
                    icon: const Icon(Icons.summarize_rounded, size: 18),
                    label: const Text('Export Report'),
                  ),
                ),
              ]),
              const SizedBox(height: 40),
            ],
          ),
        );
      },
    );
  }

  Widget _buildChapter(BuildContext context, AppState state, dynamic ch) {
    return Card(
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          leading: Container(
            width: 36, height: 36,
            decoration: BoxDecoration(color: AppTheme.accent.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
            child: Icon(Icons.folder_rounded, color: AppTheme.accent, size: 18),
          ),
          title: GestureDetector(
            onTap: () => _editTitle(context, ch.title, (val) => state.updateChapterTitle(ch.id, val)),
            child: Text(ch.title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
          ),
          subtitle: Text('${ch.lessons.length} lesson${ch.lessons.length != 1 ? 's' : ''}', style: TextStyle(fontSize: 12, color: AppTheme.textMuted)),
          trailing: Row(mainAxisSize: MainAxisSize.min, children: [
            IconButton(icon: Icon(Icons.add_rounded, size: 20, color: AppTheme.textMuted), onPressed: () => state.addLesson(ch.id), tooltip: 'Add lesson'),
            IconButton(icon: Icon(Icons.delete_outline_rounded, size: 20, color: AppTheme.textMuted), onPressed: () => state.removeChapter(ch.id), tooltip: 'Remove chapter'),
          ]),
          initiallyExpanded: true,
          children: ch.lessons.map<Widget>((l) => ListTile(
            dense: true,
            contentPadding: const EdgeInsets.symmetric(horizontal: 24),
            leading: Icon(Icons.description_rounded, size: 16, color: AppTheme.success),
            title: GestureDetector(
              onTap: () => _editTitle(context, l.title, (val) => state.updateLessonTitle(ch.id, l.id, val)),
              child: Text(l.title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
            ),
            trailing: Row(mainAxisSize: MainAxisSize.min, children: [
              BadgeChip(label: '${l.wordCount}w', color: AppTheme.accent),
              const SizedBox(width: 4),
              IconButton(
                icon: Icon(Icons.close_rounded, size: 16, color: AppTheme.textMuted),
                onPressed: () => state.removeLesson(ch.id, l.id),
                visualDensity: VisualDensity.compact,
              ),
            ]),
          )).toList(),
        ),
      ),
    );
  }

  void _editTitle(BuildContext context, String current, Function(String) onSave) {
    final controller = TextEditingController(text: current);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Title'),
        content: TextField(controller: controller, autofocus: true, decoration: const InputDecoration(hintText: 'Enter title')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(onPressed: () { onSave(controller.text); Navigator.pop(ctx); }, child: const Text('Save')),
        ],
      ),
    );
  }
}
