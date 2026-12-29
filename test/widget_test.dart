import 'package:dev_pilot/features/review/models/review_report.dart';
import 'package:dev_pilot/features/review/repository/review_repository.dart';
import 'package:dev_pilot/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _ReviewRepository implements ReviewRepository {
  _ReviewRepository({this.fail = false});
  final bool fail;
  final List<String> inputs = [];

  @override
  Future<ReviewReport> analyze(String code) async {
    inputs.add(code);
    if (fail) throw const FormatException('offline');
    return const ReviewReport(
      lines: 3,
      findings: [
        Finding(
          rule: 'insecure_transport',
          severity: 'medium',
          line: 2,
          title: 'Possible insecure HTTP transport',
          recommendation: 'Use HTTPS.',
        ),
      ],
    );
  }
}

void main() {
  Future<void> open(WidgetTester tester, _ReviewRepository repo) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [reviewRepositoryProvider.overrideWithValue(repo)],
        child: const DevPilotApp(),
      ),
    );
  }

  testWidgets('analyzes code and opens finding', (tester) async {
    final repo = _ReviewRepository();
    await open(tester, repo);
    await tester.tap(find.text('Load sample'));
    await tester.tap(find.text('Run review'));
    await tester.pumpAndSettle();
    expect(repo.inputs, hasLength(1));
    expect(find.text('Possible insecure HTTP transport'), findsOneWidget);
    await tester.tap(find.text('Possible insecure HTTP transport'));
    await tester.pumpAndSettle();
    expect(find.text('Use HTTPS.'), findsOneWidget);
  });

  testWidgets('empty code cannot run a review', (tester) async {
    final repo = _ReviewRepository();
    await open(tester, repo);
    await tester.tap(find.text('Run review'));
    await tester.pumpAndSettle();
    expect(repo.inputs, isEmpty);
  });

  testWidgets('request failure shows error', (tester) async {
    await open(tester, _ReviewRepository(fail: true));
    await tester.tap(find.text('Load sample'));
    await tester.tap(find.text('Run review'));
    await tester.pumpAndSettle();
    expect(find.text('Review unavailable. Please retry.'), findsOneWidget);
  });
}
