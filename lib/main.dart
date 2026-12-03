import 'package:material_ui/material_ui.dart';

import 'screens/dashboard_screen.dart';
import 'theme/tracker_theme.dart';

void main() {
  runApp(const StrideTrackerApp());
}

class StrideTrackerApp extends StatelessWidget {
  const StrideTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Stride — Footstep Tracker',
      debugShowCheckedModeBanner: false,
      theme: TrackerTheme.dark(),
      home: const ActivityDashboardScreen(),
    );
  }
}
