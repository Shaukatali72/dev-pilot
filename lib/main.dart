import 'package:dev_pilot/config/app_theme.dart';
import 'package:dev_pilot/features/review/views/review_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() => runApp(const ProviderScope(child: DevPilotApp()));

class DevPilotApp extends StatelessWidget {
  const DevPilotApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'DevPilot',
    theme: AppTheme.dark,
    debugShowCheckedModeBanner: false,
    home: const ReviewPage(),
  );
}
