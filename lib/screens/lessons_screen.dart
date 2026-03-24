import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../theme.dart';
import '../widgets/common_widgets.dart';

class LessonsScreen extends StatefulWidget {
  const LessonsScreen({super.key});

  @override
  State<LessonsScreen> createState() => _LessonsScreenState();
}

class _LessonsScreenState extends State<LessonsScreen> {
  String? _expandedId;
  String _search = '';

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, state, _) {
        if (!state.hasCourse) {
          return Scaffold(appBar: AppBar(title: const Text('Lessons')), body: const Center(child: Text('No lessons available.')));
        }

        final allLessons = <_LessonItem>[];
        for (final ch in state.course!.chapters) {
          for (final l in ch.lessons) {
            allLessons.add(_LessonItem(lesson: l, chTitle: ch.title, chId: ch.id));
          }
        }

        final filtered = _search.isEmpty
            ? allLessons
            : allLessons.where((l) => l.lesson.title.toLowerCase().contains(_search.toLowerCase()) || l.chTitle.toLowerCase().contains(_search.toLowerCase())).toList();

        return Scaffold(
          appBar: AppBar(title: const Text('Lesson Review')),
          body: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'Search lessons…',
                      prefixIcon: Icon(Icons.search_rounded, color: AppTheme.textMuted),
                    ),
                    onChanged: (v) => setState(() => _search = v),
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: filtered.length,
                    itemBuilder: (_, i) {
                      final item = filtered[i];
                      final expanded = _expandedId == item.lesson.id;
                      return Card(
                        child: Column(
                          children: [
                            ListTile(
                              onTap: () => setState(() => _expandedId = expanded ? null : item.lesson.id),
                              leading: CircleAvatar(
                                radius: 16,
                                backgroundColor: AppTheme.accent.withValues(alpha: 0.1),
                                child: Text('${i + 1}', style: TextStyle(fontSize: 12, color: AppTheme.accent, fontWeight: FontWeight.w600)),
                              ),
                              title: Text(item.lesson.title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                              subtitle: Row(children: [
                                BadgeChip(label: item.chTitle, color: AppTheme.accent),
                                const SizedBox(width: 6),
                                Text('${item.lesson.wordCount}w', style: TextStyle(fontSize: 11, color: AppTheme.textMuted)),
                              ]),
                              trailing: Icon(expanded ? Icons.expand_less_rounded : Icons.expand_more_rounded, color: AppTheme.textMuted),
                            ),
                            if (expanded)
                              Padding(
                                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (item.lesson.keywords.isNotEmpty) ...[
                                      Wrap(
                                        spacing: 4, runSpacing: 4,
                                        children: item.lesson.keywords.map((k) => BadgeChip(label: k, color: AppTheme.purple)).toList(),
                                      ),
                                      const SizedBox(height: 12),
                                    ],
                                    TextField(
                                      controller: TextEditingController(text: item.lesson.content),
                                      maxLines: 6,
                                      style: TextStyle(fontSize: 13, fontFamily: 'monospace', color: AppTheme.textPrimary),
                                      decoration: const InputDecoration(hintText: 'Lesson content...'),
                                      onChanged: (v) => state.updateLessonContent(item.chId, item.lesson.id, v),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _LessonItem {
  final dynamic lesson;
  final String chTitle;
  final String chId;
  _LessonItem({required this.lesson, required this.chTitle, required this.chId});
}
