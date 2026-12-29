import 'package:dev_pilot/features/review/models/review_report.dart';
import 'package:dev_pilot/features/review/repository/review_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ReviewState {
  const ReviewState({this.report, this.isRunning = false, this.error = false});
  final ReviewReport? report;
  final bool isRunning;
  final bool error;
}

final reviewControllerProvider =
    NotifierProvider<ReviewController, ReviewState>(ReviewController.new);

class ReviewController extends Notifier<ReviewState> {
  @override
  ReviewState build() => const ReviewState();

  Future<void> run(String code) async {
    if (code.trim().isEmpty || code.length > 20000 || state.isRunning) return;
    final repository = ref.read(reviewRepositoryProvider);
    state = const ReviewState(isRunning: true);
    try {
      final result = await repository.analyze(code);
      if (!ref.mounted) return;
      state = ReviewState(report: result);
    } on Exception {
      if (!ref.mounted) return;
      state = const ReviewState(error: true);
    }
  }
}
