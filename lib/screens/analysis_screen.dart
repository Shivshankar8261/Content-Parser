import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../theme.dart';
import '../widgets/common_widgets.dart';
import 'report_screen.dart';

class AnalysisScreen extends StatelessWidget {
  const AnalysisScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, state, _) {
        if (!state.hasData) {
          return SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(40),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.analytics_rounded, size: 56, color: AppTheme.textMuted),
                  const SizedBox(height: 16),
                  Text('No Data Available', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  Text('Upload and parse files first.', style: TextStyle(color: AppTheme.textMuted)),
                ]),
              ),
            ),
          );
        }

        final meta = state.metadata!;
        final kws = state.keywords;
        final top10 = kws.take(10).toList();
        final maxCount = top10.isNotEmpty ? top10.first.count : 1;

        return SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text('Analysis', style: Theme.of(context).textTheme.headlineLarge),
              const SizedBox(height: 4),
              Text('Keyword frequency and document metadata', style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 24),

              // Metadata stats
              Row(children: [
                Expanded(child: StatCard(icon: Icons.text_fields_rounded, value: '${meta.wordCount}', label: 'Words', color: AppTheme.accent)),
                const SizedBox(width: 12),
                Expanded(child: StatCard(icon: Icons.title_rounded, value: '${meta.headingCount}', label: 'Headings', color: AppTheme.purple)),
              ]),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(child: StatCard(icon: Icons.view_list_rounded, value: '${meta.lineCount}', label: 'Lines', color: AppTheme.success)),
                const SizedBox(width: 12),
                Expanded(child: StatCard(icon: Icons.timer_rounded, value: meta.estimatedReadTime, label: 'Read Time', color: AppTheme.orange)),
              ]),

              // Extracted text preview
              const SectionHeader(title: 'Text Preview'),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        state.parsed.first.raw.length > 500
                            ? '${state.parsed.first.raw.substring(0, 500)}…'
                            : state.parsed.first.raw,
                        style: TextStyle(fontSize: 13, fontFamily: 'monospace', color: AppTheme.textSecondary),
                      ),
                    ],
                  ),
                ),
              ),

              // Top Keywords Bar Chart
              const SectionHeader(title: 'Top Keywords'),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: top10.map((k) {
                      final pct = k.count / maxCount;
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 5),
                        child: Row(children: [
                          SizedBox(width: 80, child: Text(k.word, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500), overflow: TextOverflow.ellipsis)),
                          const SizedBox(width: 10),
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: pct, minHeight: 22,
                                backgroundColor: AppTheme.surface,
                                valueColor: AlwaysStoppedAnimation(Color.lerp(AppTheme.accent, AppTheme.purple, pct)!),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          SizedBox(width: 36, child: Text('${k.count}', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppTheme.textPrimary))),
                        ]),
                      );
                    }).toList(),
                  ),
                ),
              ),

              // Keyword frequency table
              const SectionHeader(title: 'Keyword Frequency Table'),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Table(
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
                          Padding(padding: const EdgeInsets.all(10), child: Text('Keyword', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: AppTheme.textPrimary))),
                          Padding(padding: const EdgeInsets.all(10), child: Text('Count', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: AppTheme.textPrimary), textAlign: TextAlign.right)),
                        ],
                      ),
                      ...kws.take(20).map((k) => TableRow(
                        children: [
                          Padding(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8), child: Text(k.word, style: TextStyle(fontSize: 13, color: AppTheme.textSecondary))),
                          Padding(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8), child: Text('${k.count}', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.textPrimary), textAlign: TextAlign.right)),
                        ],
                      )),
                    ],
                  ),
                ),
              ),

              // All keywords as chips
              const SectionHeader(title: 'All Keywords'),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Wrap(
                    spacing: 6, runSpacing: 6,
                    children: kws.take(30).map((k) => BadgeChip(label: '${k.word} (${k.count})', color: AppTheme.purple)).toList(),
                  ),
                ),
              ),

              // Chapter-keyword heatmap
              if (state.distribution != null && state.distribution!.matrix.isNotEmpty) ...[
                const SectionHeader(title: 'Chapter × Keyword Distribution'),
                Card(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.all(12),
                    child: _buildHeatmap(state.distribution!),
                  ),
                ),
              ],

              // Metadata card
              const SectionHeader(title: 'Document Metadata'),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _metaRow('Title', meta.title),
                      _metaRow('Word Count', '${meta.wordCount}'),
                      _metaRow('Headings', '${meta.headingCount}'),
                      _metaRow('Lines', '${meta.lineCount}'),
                      _metaRow('Read Time', meta.estimatedReadTime),
                      _metaRow('Est. Chapters', '${meta.estimatedChapters}'),
                    ],
                  ),
                ),
              ),

              // View Report button
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ReportScreen())),
                  icon: const Icon(Icons.summarize_rounded, size: 20),
                  label: const Text('View Full Report & Export'),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        );
      },
    );
  }

  Widget _metaRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 100, child: Text(label, style: TextStyle(fontSize: 12, color: AppTheme.textMuted, fontWeight: FontWeight.w600))),
          Expanded(child: Text(value, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppTheme.textPrimary))),
        ],
      ),
    );
  }

  Widget _buildHeatmap(dynamic dist) {
    int maxVal = 1;
    for (final row in dist.matrix) {
      for (final kw in dist.keywords) {
        final v = row.counts[kw] ?? 0;
        if (v > maxVal) maxVal = v;
      }
    }

    return DataTable(
      columnSpacing: 8,
      headingRowHeight: 40,
      dataRowMinHeight: 32,
      dataRowMaxHeight: 32,
      headingRowColor: WidgetStateProperty.all(AppTheme.surface),
      columns: [
        const DataColumn(label: Text('Chapter', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600))),
        ...dist.keywords.map<DataColumn>((kw) => DataColumn(
          label: RotatedBox(quarterTurns: 3, child: Text(kw, style: const TextStyle(fontSize: 10), overflow: TextOverflow.ellipsis)),
        )),
      ],
      rows: dist.matrix.map<DataRow>((row) => DataRow(
        cells: [
          DataCell(SizedBox(width: 90, child: Text(row.chapter, style: const TextStyle(fontSize: 11), overflow: TextOverflow.ellipsis))),
          ...dist.keywords.map<DataCell>((kw) {
            final val = row.counts[kw] ?? 0;
            final intensity = val / maxVal;
            return DataCell(Container(
              width: 28, height: 24,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: val == 0 ? AppTheme.surface : AppTheme.accent.withValues(alpha: 0.1 + intensity * 0.5),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(val > 0 ? '$val' : '', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: val > 0 ? Colors.white : AppTheme.textMuted)),
            ));
          }),
        ],
      )).toList(),
    );
  }
}
