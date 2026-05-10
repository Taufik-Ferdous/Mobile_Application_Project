import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme.dart';
import 'views/main_navigation.dart';
import 'views/login_page.dart';
import 'providers/auth_provider.dart';

void main() {
  runApp(
    const ProviderScope(
      child: MediaTrackerApp(),
    ),
  );
}

class MediaTrackerApp extends ConsumerWidget {
  const MediaTrackerApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);

    return MaterialApp(
      title: 'Media Tracker',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: authState.user == null ? LoginPage() : const MainNavigation(),
    );
  }
}
