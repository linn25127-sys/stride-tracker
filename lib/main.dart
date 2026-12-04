import 'package:material_ui/material_ui.dart';

import 'screens/badges_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/report_screen.dart';
import 'screens/today_screen.dart';
import 'services/walkly_native_service.dart';
import 'state/walkly_state.dart';
import 'theme/walkly_theme.dart';
import 'widgets/walkly_dialogs.dart';

void main() {
  runApp(const WalklyApp());
}

class WalklyApp extends StatefulWidget {
  const WalklyApp({super.key});

  @override
  State<WalklyApp> createState() => _WalklyAppState();
}

class _WalklyAppState extends State<WalklyApp> with WidgetsBindingObserver {
  final WalklyState _state = WalklyState();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _state.initialize();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _state.onAppResumed();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Walkly — Step Counter',
      debugShowCheckedModeBanner: false,
      theme: WalklyTheme.light(),
      home: ListenableBuilder(
        listenable: _state,
        builder: (context, _) {
          if (!_state.loaded) {
            return const Scaffold(
              backgroundColor: WalklyColors.bg,
              body: Center(
                child: CircularProgressIndicator(color: WalklyColors.coral),
              ),
            );
          }
          if (!_state.onboardingComplete) {
            return WalklyOnboardingScreen(state: _state);
          }
          return _WalklyMainShell(state: _state);
        },
      ),
    );
  }
}

class _WalklyMainShell extends StatefulWidget {
  const _WalklyMainShell({required this.state});

  final WalklyState state;

  @override
  State<_WalklyMainShell> createState() => _WalklyMainShellState();
}

class _WalklyMainShellState extends State<_WalklyMainShell> {
  bool _showingCelebration = false;

  @override
  void initState() {
    super.initState();
    widget.state.addListener(_checkGoalCelebration);
  }

  @override
  void dispose() {
    widget.state.removeListener(_checkGoalCelebration);
    super.dispose();
  }

  Future<void> _checkGoalCelebration() async {
    if (widget.state.pendingGoalCelebration &&
        !_showingCelebration &&
        mounted) {
      _showingCelebration = true;
      widget.state.dismissGoalCelebration();
      await showGoalReachedDialog(context, widget.state.dailyGoal);
      _showingCelebration = false;
    }
  }

  Future<void> _handleBackPress() async {
    // If on another tab, smoothly return to Today tab first
    if (widget.state.selectedTab != 0) {
      widget.state.setTab(0);
      return;
    }
    // Show custom blurred Exit Confirmation Dialog
    final shouldExit = await showWalklyExitDialog(context);
    if (shouldExit) {
      await WalklyNativeService.instance.exitApp();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final screens = [
      TodayScreen(state: state),
      ReportScreen(state: state),
      BadgesScreen(state: state),
      ProfileScreen(state: state),
    ];

    const navItems = [
      (Icons.explore_outlined, Icons.explore_rounded, 'Today'),
      (Icons.bar_chart_outlined, Icons.bar_chart_rounded, 'Report'),
      (Icons.emoji_events_outlined, Icons.emoji_events_rounded, 'Badges'),
      (Icons.person_outline_rounded, Icons.person_rounded, 'Me'),
    ];

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _handleBackPress();
        }
      },
      child: Scaffold(
        backgroundColor: WalklyColors.bg,
        body: SafeArea(
          bottom: false,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            child: KeyedSubtree(
              key: ValueKey(state.selectedTab),
              child: screens[state.selectedTab],
            ),
          ),
        ),
        bottomNavigationBar: Container(
          decoration: const BoxDecoration(
            color: WalklyColors.surface,
            border: Border(top: BorderSide(color: WalklyColors.hairline)),
          ),
          child: SafeArea(
            top: false,
            child: SizedBox(
              height: 66,
              child: Row(
                children: List.generate(navItems.length, (i) {
                  final selected = state.selectedTab == i;
                  final item = navItems[i];
                  return Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => state.setTab(i),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            selected ? item.$2 : item.$1,
                            size: 24,
                            color: selected
                                ? WalklyColors.ink
                                : WalklyColors.inkMuted,
                          ),
                          const SizedBox(height: 3),
                          Text(
                            item.$3,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: selected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: selected
                                  ? WalklyColors.ink
                                  : WalklyColors.inkMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
