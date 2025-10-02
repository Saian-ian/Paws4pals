import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'theme.dart';
import 'navigation/root_nav.dart';

class SmartSafeVestApp extends ConsumerWidget {
  const SmartSafeVestApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      title: 'Smart Safe Vest',
      debugShowCheckedModeBanner: false,
      theme: buildDarkTheme(),
      home: const RootNav(),
    );
  }
}
