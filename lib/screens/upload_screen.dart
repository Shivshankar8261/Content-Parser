import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import '../providers/app_state.dart';
import '../theme.dart';
import '../widgets/common_widgets.dart';
import 'progress_screen.dart';

class UploadScreen extends StatelessWidget {
  const UploadScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, state, _) {
        return SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text('Upload Content', style: Theme.of(context).textTheme.headlineLarge),
              const SizedBox(height: 4),
              Text('Pick files or paste text for analysis', style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 24),

              // Upload area
              GestureDetector(
                onTap: () => _pickFiles(context),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppTheme.accent.withValues(alpha: 0.3), width: 2, strokeAlign: BorderSide.strokeAlignInside),
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 64, height: 64,
                        decoration: BoxDecoration(
                          color: AppTheme.accent.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Icon(Icons.cloud_upload_rounded, size: 32, color: AppTheme.accent),
                      ),
                      const SizedBox(height: 16),
                      Text('Tap to pick files', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
                      const SizedBox(height: 6),
                      Text('Supports .pdf, .md, .txt', style: TextStyle(color: AppTheme.textMuted, fontSize: 14)),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Paste text button
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _showPasteDialog(context),
                  icon: const Icon(Icons.paste_rounded, size: 20),
                  label: const Text('Paste Text Instead'),
                ),
              ),

              // File list
              if (state.files.isNotEmpty) ...[
                const SectionHeader(title: 'Selected Files'),
                ...state.files.asMap().entries.map((entry) {
                  final i = entry.key;
                  final f = entry.value;
                  final color = f.type == 'pdf' ? AppTheme.orange : f.type == 'md' ? AppTheme.purple : AppTheme.accent;
                  return Card(
                    child: ListTile(
                      leading: Container(
                        width: 40, height: 40,
                        decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
                        child: Icon(Icons.description_rounded, color: color, size: 20),
                      ),
                      title: Text(f.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                      subtitle: Row(children: [
                        Text(_formatSize(f.size), style: TextStyle(fontSize: 12, color: AppTheme.textMuted)),
                        const SizedBox(width: 8),
                        BadgeChip(label: f.type.toUpperCase(), color: color),
                      ]),
                      trailing: IconButton(
                        icon: Icon(Icons.close_rounded, color: AppTheme.textMuted, size: 20),
                        onPressed: () => state.removeFile(i),
                      ),
                    ),
                  );
                }),

                const SizedBox(height: 20),
                Row(children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _startParsing(context),
                      icon: const Icon(Icons.play_arrow_rounded, size: 20),
                      label: Text('Start Parsing (${state.files.length})'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  OutlinedButton(
                    onPressed: () => state.clearFiles(),
                    child: const Text('Clear'),
                  ),
                ]),
              ],

              const SizedBox(height: 40),
            ],
          ),
        );
      },
    );
  }

  Future<void> _pickFiles(BuildContext context) async {
    final state = context.read<AppState>();
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.custom,
      allowedExtensions: ['pdf', 'md', 'markdown', 'txt', 'text'],
      withData: true,
    );

    if (result == null) return;

    for (final file in result.files) {
      if (file.bytes == null) continue;
      final ext = file.extension?.toLowerCase() ?? '';
      if (ext == 'pdf') {
        state.addFile(file.name, null, file.bytes, file.size);
      } else {
        final text = String.fromCharCodes(file.bytes!);
        state.addFile(file.name, text, null, file.size);
      }
    }
  }

  void _showPasteDialog(BuildContext context) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(children: [
          Icon(Icons.paste_rounded, color: AppTheme.accent, size: 22),
          const SizedBox(width: 8),
          const Text('Paste Text'),
        ]),
        content: SizedBox(
          width: double.maxFinite,
          child: TextField(
            controller: controller,
            maxLines: 10,
            autofocus: true,
            decoration: const InputDecoration(
              hintText: 'Paste or type your content here…',
              border: OutlineInputBorder(),
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final text = controller.text.trim();
              if (text.isNotEmpty) {
                context.read<AppState>().addPastedText(text);
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Text added successfully')),
                );
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _startParsing(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const ProgressScreen()),
    );
  }

  String _formatSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
}
