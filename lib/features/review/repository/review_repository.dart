import 'dart:convert';
import 'dart:io';

import 'package:dev_pilot/features/review/models/review_report.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// The interface keeps the controller independent of its HTTP transport.
// ignore: one_member_abstracts
abstract interface class ReviewRepository {
  Future<ReviewReport> analyze(String code);
}

final reviewRepositoryProvider = Provider<ReviewRepository>((ref) {
  const configured = String.fromEnvironment('DEVPILOT_API_URL');
  final url = configured.isNotEmpty
      ? configured
      : Platform.isAndroid
      ? 'http://10.0.2.2:8001'
      : 'http://127.0.0.1:8001';
  return HttpReviewRepository(Uri.parse(url));
});

class HttpReviewRepository implements ReviewRepository {
  const HttpReviewRepository(this.baseUri);
  final Uri baseUri;

  @override
  Future<ReviewReport> analyze(String code) async {
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 10);
    try {
      final request = await client.postUrl(baseUri.resolve('/v1/reviews'));
      request.headers.contentType = ContentType.json;
      const token = String.fromEnvironment('PORTFOLIO_ACCESS_TOKEN');
      if (token.isNotEmpty && baseUri.scheme == 'https') {
        request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
      }
      request.write(jsonEncode({'code': code}));
      final response = await request.close().timeout(
        const Duration(seconds: 20),
      );
      if (response.statusCode != 200) {
        throw const HttpException('Review unavailable');
      }
      final body = await response
          .transform(utf8.decoder)
          .join()
          .timeout(const Duration(seconds: 10));
      final json = jsonDecode(body);
      if (json is! Map<String, Object?>) {
        throw const FormatException('Invalid review');
      }
      return ReviewReport.fromJson(json);
    } finally {
      client.close(force: true);
    }
  }
}
