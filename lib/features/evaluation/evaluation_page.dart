import 'package:dev_pilot/features/review/repository/review_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class EvaluationCase {
  const EvaluationCase(this.name, this.code, this.expectedRules);
  final String name;
  final String code;
  final Set<String> expectedRules;
}

const evaluationCases = [
  EvaluationCase('Insecure transport', "final url = 'http://example.org';", {
    'insecure_transport',
  }),
  EvaluationCase(
    'Missing mounted guard',
    'Future<void> load() async {\n await fetch();\n setState(() {});\n}',
    {'async_lifecycle'},
  ),
  EvaluationCase(
    'Mounted guard',
    'Future<void> load() async {\n await fetch();\n if (!mounted) return;\n setState(() {});\n}',
    {},
  ),
];

class EvaluationPage extends ConsumerStatefulWidget {
  const EvaluationPage({super.key});
  @override
  ConsumerState<EvaluationPage> createState() => _EvaluationPageState();
}

class _EvaluationPageState extends ConsumerState<EvaluationPage> {
  final _results = <bool>[];
  bool _busy = false;
  String? _error;
  Future<void> _evaluate() async {
    setState(() {
      _busy = true;
      _results.clear();
      _error = null;
    });
    try {
      final repository = ref.read(reviewRepositoryProvider);
      for (final item in evaluationCases) {
        final report = await repository.analyze(item.code);
        final actual = report.findings
            .where(
              (finding) =>
                  finding.rule == 'insecure_transport' ||
                  finding.rule == 'async_lifecycle',
            )
            .map((finding) => finding.rule)
            .toSet();
        final passed =
            actual.length == item.expectedRules.length &&
            actual.containsAll(item.expectedRules);
        if (!mounted) return;
        setState(() => _results.add(passed));
      }
    } on Exception {
      if (mounted) {
        setState(() => _error = 'Could not finish evaluation. Retry.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Evaluation harness')),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          'Evaluate review rules',
          style: Theme.of(context).textTheme.headlineMedium
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        const Text(
          'Runs built-in synthetic snippets through the review API. No arbitrary code is executed.',
        ),
        const SizedBox(height: 20),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Pass rate'),
                Text(
                  _results.isEmpty
                      ? 'Not run'
                      : '${(_results.where((value) => value).length / _results.length * 100).round()}%',
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${_results.length} of ${evaluationCases.length} evaluated',
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        for (var i = 0; i < evaluationCases.length; i++)
          Card(
            child: ListTile(
              leading: Icon(
                i >= _results.length
                    ? Icons.schedule
                    : _results[i]
                    ? Icons.check_circle_outline
                    : Icons.error_outline,
              ),
              title: Text(evaluationCases[i].name),
              trailing: Text(
                i >= _results.length
                    ? 'Waiting'
                    : _results[i]
                    ? 'Pass'
                    : 'Fail',
              ),
            ),
          ),
        if (_error != null) Text(_error!),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: _busy ? null : _evaluate,
          icon: const Icon(Icons.play_arrow),
          label: Text(_busy ? 'Evaluating…' : 'Run evaluation'),
        ),
        const SizedBox(height: 12),
        const Text(
          'Passing these examples does not prove arbitrary code correctness.',
        ),
      ],
    ),
  );
}
