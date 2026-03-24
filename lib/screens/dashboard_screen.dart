import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../theme.dart';
import '../widgets/common_widgets.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, state, _) {
        final totalLessons = state.course?.chapters.fold<int>(0, (s, c) => s + c.lessons.length) ?? 0;
        final totalWords = state.metadata?.wordCount ?? 0;

        return SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              // App title with icon
              Row(children: [
                Container(
                  width: 42, height: 42,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [AppTheme.accent, AppTheme.accent.withValues(alpha: 0.7)]),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.hearing_rounded, color: Colors.white, size: 22),
                ),
                const SizedBox(width: 12),
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Content Parser', style: Theme.of(context).textTheme.headlineMedium),
                  Text('Learning content pipeline', style: Theme.of(context).textTheme.bodySmall),
                ]),
              ]),
              const SizedBox(height: 24),

              // Stat cards
              Row(children: [
                Expanded(child: StatCard(icon: Icons.description_rounded, value: '${state.parsed.length}', label: 'Files Parsed', color: AppTheme.accent)),
                const SizedBox(width: 12),
                Expanded(child: StatCard(icon: Icons.vpn_key_rounded, value: '${state.keywords.length}', label: 'Keywords', color: AppTheme.purple)),
              ]),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(child: StatCard(icon: Icons.school_rounded, value: '${state.course?.chapters.length ?? 0}', label: 'Chapters', color: AppTheme.success)),
                const SizedBox(width: 12),
                Expanded(child: StatCard(icon: Icons.text_fields_rounded, value: _formatNum(totalWords), label: 'Total Words', color: AppTheme.orange)),
              ]),

              // Quick Actions
              const SectionHeader(title: 'Quick Actions'),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () => _goToTab(context, 1),
                          icon: const Icon(Icons.upload_file_rounded, size: 20),
                          label: const Text('Upload New Files'),
                        ),
                      ),
                      if (state.hasCourse) ...[
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: () => _goToTab(context, 3),
                            icon: const Icon(Icons.account_tree_rounded, size: 20),
                            label: const Text('View Course'),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              // Course summary
              if (state.hasCourse) ...[
                const SectionHeader(title: 'Course at a Glance'),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          Icon(Icons.school_rounded, color: AppTheme.accent, size: 20),
                          const SizedBox(width: 8),
                          Expanded(child: Text(state.course!.title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16))),
                          BadgeChip(label: 'Generated', color: AppTheme.success),
                        ]),
                        const Divider(height: 24),
                        Row(children: [
                          _summaryItem('${state.course!.chapters.length}', 'Chapters'),
                          _summaryItem('$totalLessons', 'Lessons'),
                          _summaryItem(state.metadata?.estimatedReadTime ?? '—', 'Read Time'),
                        ]),
                      ],
                    ),
                  ),
                ),
              ],

              // Recent Activity
              const SectionHeader(title: 'Recent Activity'),
              if (state.activity.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Center(child: Text('No activity yet. Upload some files to get started!', style: TextStyle(color: AppTheme.textMuted))),
                  ),
                )
              else
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      children: state.activity.take(6).map((a) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(children: [
                          Icon(Icons.circle, size: 6, color: AppTheme.accent),
                          const SizedBox(width: 10),
                          Expanded(child: Text(a.text, style: TextStyle(fontSize: 13, color: AppTheme.textSecondary))),
                          Text(_timeAgo(a.time), style: TextStyle(fontSize: 11, color: AppTheme.textMuted)),
                        ]),
                      )).toList(),
                    ),
                  ),
                ),
              const SizedBox(height: 40),
            ],
          ),
        );
      },
    );
  }

  Widget _summaryItem(String value, String label) {
    return Expanded(
      child: Column(children: [
        Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppTheme.textPrimary)),
        const SizedBox(height: 2),
        Text(label, style: TextStyle(fontSize: 12, color: AppTheme.textMuted)),
      ]),
    );
  }

  void _goToTab(BuildContext context, int index) {
    final nav = context.findAncestorWidgetOfExactType<BottomNavigationBar>();
    if (nav != null) nav.onTap?.call(index);
  }

  String _timeAgo(DateTime d) {
    final s = DateTime.now().difference(d).inSeconds;
    if (s < 60) return 'just now';
    if (s < 3600) return '${s ~/ 60}m ago';
    if (s < 86400) return '${s ~/ 3600}h ago';
    return '${s ~/ 86400}d ago';
  }

  String _formatNum(int n) {
    if (n >= 1000) return '${(n / 1000).toStringAsFixed(1)}k';
    return '$n';
  }
}
