import 'package:dev_pilot/features/review/models/review_report.dart';
import 'package:dev_pilot/features/review/repository/review_repository.dart';
import 'package:dev_pilot/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _FixtureRepository implements ReviewRepository {
  @override
  Future<ReviewReport> analyze(String code) async {
    final rule = code.contains('http://')
        ? 'insecure_transport'
        : code.contains('setState') && !code.contains('mounted')
        ? 'async_lifecycle'
        : null;
    return ReviewReport(
      lines: code.split('\n').length,
      findings: [
        if (rule != null)
          Finding(
            rule: rule,
            severity: 'medium',
            line: 1,
            title: 'Fixture',
            recommendation: 'Review',
          ),
      ],
    );
  }
}

void main() {
  testWidgets('evaluation reports actual pass count', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          reviewRepositoryProvider.overrideWithValue(_FixtureRepository()),
        ],
        child: const DevPilotApp(),
      ),
    );
    await tester.tap(find.byTooltip('Evaluation harness'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Run evaluation'));
    await tester.pumpAndSettle();
    expect(find.text('100%'), findsOneWidget);
    expect(find.text('Pass'), findsNWidgets(3));
  });
}
