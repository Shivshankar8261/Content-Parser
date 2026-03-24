import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../engines/exporter.dart';
import '../theme.dart';
import '../widgets/common_widgets.dart';

class ReportScreen extends StatelessWidget {
  const ReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, state, _) {
        if (!state.hasCourse) {
          return Scaffold(appBar: AppBar(title: const Text('Report')), body: const Center(child: Text('No report available.')));
        }

        final course = state.course!;
        final meta = state.metadata;
        final kws = state.keywords;
        final totalLessons = course.chapters.fold<int>(0, (s, c) => s + c.lessons.length);
        final totalWords = course.chapters.fold<int>(0, (s, c) => s + c.lessons.fold<int>(0, (ss, l) => ss + l.wordCount));

        return Scaffold(
          appBar: AppBar(title: const Text('Final Report')),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                // Export buttons
                Row(children: [
                  Expanded(child: _exportBtn(context, Icons.data_object_rounded, 'JSON', AppTheme.accent, () => _exportJson(context, course))),
                  const SizedBox(width: 8),
                  Expanded(child: _exportBtn(context, Icons.table_chart_rounded, 'CSV', AppTheme.success, () => _exportCsv(context, course))),
                  const SizedBox(width: 8),
                  Expanded(child: _exportBtn(context, Icons.text_snippet_rounded, 'Text', AppTheme.purple, () => _exportText(context, course))),
                ]),

                const SizedBox(height: 20),

                // Summary stats
                Row(children: [
                  Expanded(child: StatCard(icon: Icons.book_rounded, value: '${course.chapters.length}', label: 'Chapters', color: AppTheme.accent)),
                  const SizedBox(width: 12),
                  Expanded(child: StatCard(icon: Icons.description_rounded, value: '$totalLessons', label: 'Lessons', color: AppTheme.success)),
                ]),
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(child: StatCard(icon: Icons.vpn_key_rounded, value: '${kws.length}', label: 'Keywords', color: AppTheme.purple)),
                  const SizedBox(width: 12),
                  Expanded(child: StatCard(icon: Icons.text_fields_rounded, value: '$totalWords', label: 'Words', color: AppTheme.orange)),
                ]),

                // Keyword Summary
                if (kws.isNotEmpty) ...[
                  const SectionHeader(title: 'Keyword Summary'),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          // Keyword frequency table
                          Table(
                            columnWidths: const {
                              0: FlexColumnWidth(3),
                              1: FlexColumnWidth(1),
                            },
                            border: TableBorder(
                              horizontalInside: BorderSide(color: AppTheme.border, width: 0.5),
                            ),
                            children: [
                              TableRow(
                                decoration: BoxDecoration(color: AppTheme.surface),
                                children: [
                                  Padding(padding: const EdgeInsets.all(8), child: Text('Keyword', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: AppTheme.textPrimary))),
                                  Padding(padding: const EdgeInsets.all(8), child: Text('Freq', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12, color: AppTheme.textPrimary), textAlign: TextAlign.right)),
                                ],
                              ),
                              ...kws.take(15).map((k) => TableRow(
                                children: [
                                  Padding(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6), child: Text(k.word, style: TextStyle(fontSize: 12, color: AppTheme.textSecondary))),
                                  Padding(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6), child: Text('${k.count}', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.textPrimary), textAlign: TextAlign.right)),
                                ],
                              )),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Wrap(
                        spacing: 6, runSpacing: 6,
                        children: kws.take(20).map((k) => BadgeChip(label: '${k.word} (${k.count})', color: AppTheme.purple)).toList(),
                      ),
                    ),
                  ),
                ],

                // Course outline
                const SectionHeader(title: 'Course Outline'),
                ...course.chapters.asMap().entries.map((entry) {
                  final ci = entry.key;
                  final ch = entry.value;
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(children: [
                            Icon(Icons.folder_rounded, color: AppTheme.accent, size: 18),
                            const SizedBox(width: 8),
                            Expanded(child: Text('Chapter ${ci + 1}: ${ch.title}', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14))),
                            BadgeChip(label: '${ch.lessons.length}', color: AppTheme.accent),
                          ]),
                          const SizedBox(height: 10),
                          ...ch.lessons.asMap().entries.map((le) {
                            final li = le.key;
                            final l = le.value;
                            return Padding(
                              padding: const EdgeInsets.only(left: 8, top: 4, bottom: 4),
                              child: Row(children: [
                                Text('${ci + 1}.${li + 1}', style: TextStyle(fontSize: 12, color: AppTheme.textMuted, fontWeight: FontWeight.w600)),
                                const SizedBox(width: 8),
                                Expanded(child: Text(l.title, style: const TextStyle(fontSize: 13))),
                                Text('${l.wordCount}w', style: TextStyle(fontSize: 11, color: AppTheme.textMuted)),
                              ]),
                            );
                          }),
                        ],
                      ),
                    ),
                  );
                }),

                // Metadata
                if (meta != null) ...[
                  const SectionHeader(title: 'Document Metadata'),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          _metaRow('Title', meta.title),
                          _metaRow('Word Count', '${meta.wordCount}'),
                          _metaRow('Read Time', meta.estimatedReadTime),
                          _metaRow('Files', state.parsed.map((p) => p.fileName).join(', ')),
                        ],
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 40),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _exportBtn(BuildContext context, IconData icon, String label, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Column(children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 6),
          Text(label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: color)),
        ]),
      ),
    );
  }

  Widget _metaRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 90, child: Text(label, style: TextStyle(fontSize: 12, color: AppTheme.textMuted, fontWeight: FontWeight.w600))),
          Expanded(child: Text(value, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppTheme.textPrimary))),
        ],
      ),
    );
  }

  void _exportJson(BuildContext context, dynamic course) async {
    final content = Exporter.toJson(course);
    await Exporter.shareFile(content, 'course-structure.json', 'application/json');
    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('JSON exported')));
  }

  void _exportCsv(BuildContext context, dynamic course) async {
    final content = Exporter.toCsv(course);
    await Exporter.shareFile(content, 'course-structure.csv', 'text/csv');
    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('CSV exported')));
  }

  void _exportText(BuildContext context, dynamic course) async {
    final content = Exporter.toTextSummary(course);
    await Exporter.shareFile(content, 'course-summary.txt', 'text/plain');
    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Text summary exported')));
  }
}
