import 'dart:io';
import 'dart:ui' as ui;

import 'package:dev_pilot/features/review/models/review_report.dart';
import 'package:dev_pilot/features/review/repository/review_repository.dart';
import 'package:dev_pilot/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _ScreenshotRepository implements ReviewRepository {
  @override
  Future<ReviewReport> analyze(String code) async => const ReviewReport(
    lines: 5,
    findings: [
      Finding(
        rule: 'insecure_transport',
        severity: 'medium',
        line: 2,
        title: 'Possible insecure HTTP transport',
        recommendation: 'Use HTTPS for remote endpoints. Explicitly restrict local development exceptions.',
      ),
      Finding(
        rule: 'async_lifecycle',
        severity: 'medium',
        line: 4,
        title: 'Potential state update after asynchronous work',
        recommendation: 'Check mounted after awaiting and before updating widget state; review lifecycle ownership.',
      ),
    ],
  );
}

Future<void> _loadFont(String family, List<String> files) async {
  final root = Platform.environment['FLUTTER_ROOT']!;
  final loader = FontLoader(family);
  for (final file in files) {
    loader.addFont(
      File('$root/bin/cache/artifacts/material_fonts/$file')
          .readAsBytes()
          .then(ByteData.sublistView),
    );
  }
  await loader.load();
}

Future<void> _capture(WidgetTester tester, GlobalKey key, String name) async {
  await tester.runAsync(() async {
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 2);
    try {
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      await File('docs/screenshots/$name.png')
          .writeAsBytes(bytes!.buffer.asUint8List());
    } finally {
      image.dispose();
    }
  });
}

void main() {
  final captureEnabled = Platform.environment['CAPTURE_SCREENSHOTS'] == '1';
  testWidgets('capture mobile UI screenshots', (tester) async {
    await tester.runAsync(() async {
      await _loadFont('Roboto', [
        'Roboto-Regular.ttf',
        'Roboto-Medium.ttf',
        'Roboto-Bold.ttf',
      ]);
      await _loadFont('MaterialIcons', ['MaterialIcons-Regular.otf']);
      final root = Platform.environment['FLUTTER_ROOT']!;
      final mono = FontLoader('monospace')
        ..addFont(
          File(
            '$root/bin/cache/dart-sdk/bin/resources/devtools/assets/fonts/Roboto_Mono/RobotoMono-Regular.ttf',
          ).readAsBytes().then(ByteData.sublistView),
        );
      await mono.load();
      await Directory('docs/screenshots').create(recursive: true);
    });
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final key = GlobalKey();
    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: ProviderScope(
          overrides: [
            reviewRepositoryProvider.overrideWithValue(_ScreenshotRepository()),
          ],
          child: const DevPilotApp(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Load sample'));
    await tester.pumpAndSettle();
    await _capture(tester, key, 'review');
    await tester.tap(find.text('Run review'));
    await tester.pumpAndSettle();
    await _capture(tester, key, 'findings');
    await tester.tap(find.text('Possible insecure HTTP transport'));
    await tester.pumpAndSettle();
    await _capture(tester, key, 'finding-detail');

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Evaluation harness'));
    await tester.pumpAndSettle();
    await _capture(tester, key, 'evaluation');
  }, skip: !captureEnabled);
}
