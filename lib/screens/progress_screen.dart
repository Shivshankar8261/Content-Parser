import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_state.dart';
import '../theme.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  final _logs = <String>[];
  bool _started = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _run());
  }

  Future<void> _run() async {
    if (_started) return;
    _started = true;
    final state = context.read<AppState>();

    state.addListener(_onStateChange);

    try {
      await state.runPipeline();
      await Future.delayed(const Duration(milliseconds: 800));
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      setState(() => _logs.add('Error: $e'));
    }
  }

  void _onStateChange() {
    final state = context.read<AppState>();
    if (state.progressMessage.isNotEmpty && (_logs.isEmpty || _logs.last != state.progressMessage)) {
      setState(() => _logs.add(state.progressMessage));
    }
  }

  @override
  void dispose() {
    context.read<AppState>().removeListener(_onStateChange);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, state, _) {
        return Scaffold(
          appBar: AppBar(title: const Text('Processing')),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  // Steps
                  Row(children: [
                    _stepDot('Cleaning\nText', 1, state.currentStep),
                    _stepLine(1, state.currentStep),
                    _stepDot('Analyzing\nKeywords', 2, state.currentStep),
                    _stepLine(2, state.currentStep),
                    _stepDot('Generating\nStructure', 3, state.currentStep),
                  ]),
                  const SizedBox(height: 32),

                  // Progress indicator
                  if (state.currentStep > 0 && state.currentStep < 4)
                    LinearProgressIndicator(
                      backgroundColor: AppTheme.surface,
                      valueColor: AlwaysStoppedAnimation(AppTheme.accent),
                    ),

                  if (state.currentStep == 4)
                    LinearProgressIndicator(value: 1.0, color: AppTheme.success, backgroundColor: AppTheme.surface),

                  const SizedBox(height: 24),

                  // Log output
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppTheme.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppTheme.border),
                      ),
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _logs.length,
                        itemBuilder: (_, i) {
                          final isLast = i == _logs.length - 1;
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('› ', style: TextStyle(color: AppTheme.accent, fontWeight: FontWeight.bold)),
                                Expanded(
                                  child: Text(
                                    _logs[i],
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontFamily: 'monospace',
                                      color: isLast ? AppTheme.textPrimary : AppTheme.textSecondary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ),

                  if (state.currentStep == 4)
                    Padding(
                      padding: const EdgeInsets.only(top: 16),
                      child: Row(children: [
                        Icon(Icons.check_circle_rounded, color: AppTheme.success, size: 20),
                        const SizedBox(width: 8),
                        Text('Complete! Returning to app…', style: TextStyle(color: AppTheme.success, fontWeight: FontWeight.w600)),
                      ]),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _stepDot(String label, int step, int current) {
    final completed = current > step || current == 4;
    final active = current == step;
    final color = completed ? AppTheme.success : active ? AppTheme.accent : AppTheme.textMuted;

    return Expanded(
      child: Column(
        children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: completed ? AppTheme.success : active ? AppTheme.accent.withValues(alpha: 0.1) : AppTheme.surface,
              border: Border.all(color: color, width: 2),
            ),
            child: Icon(
              completed ? Icons.check_rounded : active ? Icons.hourglass_top_rounded : Icons.circle_outlined,
              size: 18, color: completed ? Colors.white : color,
            ),
          ),
          const SizedBox(height: 8),
          Text(label, textAlign: TextAlign.center, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: color)),
        ],
      ),
    );
  }

  Widget _stepLine(int step, int current) {
    final color = current > step ? AppTheme.success : AppTheme.border;
    return Container(width: 24, height: 2, color: color);
  }
}
