import 'package:material_ui/material_ui.dart';

import 'screens/goals_screen.dart';
import 'screens/home_screen.dart';
import 'screens/insights_screen.dart';
import 'screens/live_walk_screen.dart';
import 'screens/splash_screen.dart';
import 'state/stride_state.dart';
import 'theme/stride_theme.dart';
import 'widgets/stride_nav_bar.dart';

void main() {
  runApp(const StrideApp());
}

class StrideApp extends StatefulWidget {
  const StrideApp({super.key});

  @override
  State<StrideApp> createState() => _StrideAppState();
}

class _StrideAppState extends State<StrideApp> {
  final StrideState _state = StrideState();
  bool _showSplash = true;

  @override
  void initState() {
    super.initState();
    _state.initSensor();
  }

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'STRIDE — Step Counter',
      debugShowCheckedModeBanner: false,
      theme: StrideTheme.dark(),
      home: AnimatedSwitcher(
        duration: const Duration(milliseconds: 420),
        switchInCurve: Curves.easeOutCubic,
        child: _showSplash
            ? StrideSplashScreen(
                key: const ValueKey('splash'),
                onFinished: () => setState(() => _showSplash = false),
              )
            : ListenableBuilder(
                key: const ValueKey('shell'),
                listenable: _state,
                builder: (context, _) => _StrideShell(state: _state),
              ),
      ),
    );
  }
}

class _StrideShell extends StatelessWidget {
  const _StrideShell({required this.state});

  final StrideState state;

  @override
  Widget build(BuildContext context) {
    final screens = [
      HomeScreen(state: state),
      LiveWalkScreen(state: state),
      InsightsScreen(state: state),
      GoalsScreen(state: state),
    ];

    return Scaffold(
      extendBody: true,
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 240),
              child: KeyedSubtree(
                key: ValueKey(state.selectedTab),
                child: screens[state.selectedTab],
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: StrideNavBar(
                currentIndex: state.selectedTab,
                onTap: state.setTab,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
