import 'dart:async';

import 'package:dev_pilot/config/app_theme.dart';
import 'package:dev_pilot/features/evaluation/evaluation_page.dart';
import 'package:dev_pilot/features/review/controllers/review_controller.dart';
import 'package:dev_pilot/features/review/models/review_report.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const sample = '''
Future<void> loadProfile() async {
  final url = 'http://example.org/profile';
  await fetchProfile(url);
  setState(() {});
}''';

class ReviewPage extends ConsumerStatefulWidget {
  const ReviewPage({super.key});

  @override
  ConsumerState<ReviewPage> createState() => _ReviewPageState();
}

class _ReviewPageState extends ConsumerState<ReviewPage> {
  final _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _run() {
    unawaited(ref.read(reviewControllerProvider.notifier).run(_code.text));
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(reviewControllerProvider);
    final report = state.report;
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: 'Evaluation harness',
            icon: const Icon(Icons.science_outlined),
            onPressed: () => Navigator.of(context).push<void>(
              MaterialPageRoute(builder: (_) => const EvaluationPage()),
            ),
          ),
        ],
        title: const Row(
          children: [
            Icon(Icons.code, color: AppTheme.accent, size: 28),
            SizedBox(width: 10),
            Text('DevPilot', style: TextStyle(fontWeight: FontWeight.w700)),
          ],
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  'Code review',
                  style: Theme.of(context).textTheme.headlineMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Review Dart snippets for common engineering pitfalls.',
                ),
                const SizedBox(height: 16),
                const _ModeNotice(),
                const SizedBox(height: 20),
                if (report != null) ...[
                  const SizedBox(height: 24),
                  Text('Mode: ${report.mode}'),
                  _Summary(report: report),
                  const SizedBox(height: 20),
                  Text(
                    'Review findings',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 10),
                  if (report.findings.isEmpty)
                    const Text(
                      'No candidates flagged by the current checks. This does not prove the code is safe.',
                    ),
                  for (final finding in report.findings)
                    _FindingTile(finding: finding),
                ],
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Dart source',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                    TextButton(
                      onPressed: state.isRunning
                          ? null
                          : () => _code.text = sample,
                      child: const Text('Load sample'),
                    ),
                  ],
                ),
                TextField(
                  controller: _code,
                  maxLength: 20000,
                  minLines: 5,
                  maxLines: 9,
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
                  decoration: const InputDecoration(
                    hintText: 'Paste a Dart snippet…',
                    labelText: 'Source code',
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: state.isRunning ? null : _run,
                  icon: const Icon(Icons.play_arrow),
                  label: Text(state.isRunning ? 'Reviewing…' : 'Run review'),
                ),
                if (state.isRunning)
                  const Padding(
                    padding: EdgeInsets.only(top: 16),
                    child: LinearProgressIndicator(),
                  ),
                if (state.error)
                  Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: Text(
                      'Review unavailable. Please retry.',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ModeNotice extends StatelessWidget {
  const _ModeNotice();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: AppTheme.panel,
      borderRadius: BorderRadius.circular(16),
    ),
    child: const Row(
      children: [
        Icon(Icons.shield_outlined, color: AppTheme.accent),
        SizedBox(width: 12),
        Expanded(
          child: Text(
            'Advisory review. If configured, code may be sent to the AI provider. Only use non-sensitive samples.',
          ),
        ),
      ],
    ),
  );
}

class _Summary extends StatelessWidget {
  const _Summary({required this.report});
  final ReviewReport report;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: _Metric(label: 'Lines reviewed', value: report.lines),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: _Metric(label: 'Findings', value: report.findings.length),
      ),
    ],
  );
}

class _Metric extends StatelessWidget {
  const _Metric({required this.label, required this.value});
  final String label;
  final int value;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: AppTheme.panel,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$value',
          style: const TextStyle(
            color: AppTheme.accent,
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(label),
      ],
    ),
  );
}

class _FindingTile extends StatelessWidget {
  const _FindingTile({required this.finding});
  final Finding finding;

  @override
  Widget build(BuildContext context) => Card(
    color: AppTheme.panel,
    child: ListTile(
      leading: Icon(
        Icons.warning_amber,
        color: finding.severity == 'high' ? Colors.redAccent : Colors.amber,
      ),
      title: Text(finding.title),
      subtitle: Text(
        '${finding.severity.toUpperCase()} · Line ${finding.line}',
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => Navigator.of(context).push<void>(
        MaterialPageRoute<void>(builder: (_) => FindingPage(finding: finding)),
      ),
    ),
  );
}

class FindingPage extends StatelessWidget {
  const FindingPage({required this.finding, super.key});
  final Finding finding;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Finding detail')),
    body: ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text(
          '${finding.severity.toUpperCase()} · LINE ${finding.line}',
          style: const TextStyle(
            color: AppTheme.accent,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 16),
        Text(finding.title, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 24),
        Text('Recommendation', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 12),
        Text(finding.recommendation),
        const SizedBox(height: 24),
        const Text(
          'This is an advisory candidate. Review the source manually and verify with the Dart analyzer and tests.',
        ),
      ],
    ),
  );
}
