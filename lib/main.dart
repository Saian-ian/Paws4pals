import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'src/core/app_theme.dart';
import 'src/core/providers.dart';
import 'src/ui/screens/monitoring_screen.dart';
import 'src/ui/screens/health_panel_screen.dart';
import 'src/ui/screens/vest_details_screen.dart';
import 'src/core/notifications/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await NotificationService.instance.initialize();
  runApp(const ProviderScope(child: SmartSafeVestApp()));
}

class SmartSafeVestApp extends StatefulWidget {
  const SmartSafeVestApp({super.key});
  @override
  State<SmartSafeVestApp> createState() => _SmartSafeVestAppState();
}

class _SmartSafeVestAppState extends State<SmartSafeVestApp> {
  int _index = 0;
  final _pages = const [
    MonitoringScreen(),
    HealthPanelScreen(),
    VestDetailsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smart Safe Vest',
      debugShowCheckedModeBanner: false,
      theme: buildDarkTheme(),
      home: Scaffold(
        appBar: AppBar(title: const Text('Smart Safe Monitoring'), centerTitle: true),
        body: _pages[_index],
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (i) => setState(() => _index = i),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
            NavigationDestination(icon: Icon(Icons.favorite_outline), label: 'Vitals'),
            NavigationDestination(icon: Icon(Icons.gps_fixed), label: 'Details'),
          ],
        ),
      ),
    );
  }
}

