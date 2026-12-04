import 'package:material_ui/material_ui.dart';

import '../theme/stride_theme.dart';
import '../widgets/runner_emblem.dart';
import '../widgets/segmented_progress_bar.dart';
import '../widgets/topo_background.dart';

/// 3-Stage STRIDE Loading Animation:
/// Stage 1 (0–35%): Ignition runner emblem with speed trails
/// Stage 2 (35–82%): Sensor sync pulse + segmented bar (0% -> 82%)
/// Stage 3 (82–100%): STRIDE. brand lock-in -> auto transition to Home
class StrideSplashScreen extends StatefulWidget {
  const StrideSplashScreen({super.key, required this.onFinished});

  final VoidCallback onFinished;

  @override
  State<StrideSplashScreen> createState() => _StrideSplashScreenState();
}

class _StrideSplashScreenState extends State<StrideSplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _timeline;
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();

    _timeline = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    );

    _timeline.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        widget.onFinished();
      }
    });
    _timeline.forward();
  }

  @override
  void dispose() {
    _timeline.dispose();
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: StrideColors.obsidian,
      body: Stack(
        children: [
          const Positioned.fill(
            child: CustomPaint(painter: TopoContourPainter(opacity: 0.06)),
          ),
          SafeArea(
            child: AnimatedBuilder(
              animation: Listenable.merge([_timeline, _pulse]),
              builder: (context, _) {
                final t = Curves.easeInOutCubic.transform(_timeline.value);
                final pct = (t * 100).round();
                final showBrand = t >= 0.78;
                final showSyncBar = t >= 0.16;

                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Column(
                    children: [
                      const Spacer(flex: 3),

                      // Morph between Runner Emblem (Stage 1 & 2) and STRIDE. Wordmark (Stage 3)
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 360),
                        switchInCurve: Curves.easeOutCubic,
                        transitionBuilder: (child, anim) => FadeTransition(
                          opacity: anim,
                          child: ScaleTransition(
                            scale: Tween(begin: 0.90, end: 1.0).animate(anim),
                            child: child,
                          ),
                        ),
                        child: showBrand
                            ? Row(
                                key: const ValueKey('brand'),
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  const Text(
                                    'STRIDE',
                                    style: TextStyle(
                                      fontSize: 48,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: -1.5,
                                      color: StrideColors.white,
                                      height: 1.0,
                                    ),
                                  ),
                                  Container(
                                    width: 10,
                                    height: 10,
                                    margin: const EdgeInsets.only(
                                      left: 3,
                                      bottom: 6,
                                    ),
                                    color: StrideColors.volt,
                                  ),
                                ],
                              )
                            : RunnerEmblem(
                                key: const ValueKey('runner'),
                                pulse: _pulse.value,
                                size: 152,
                              ),
                      ),

                      const Spacer(flex: 3),

                      // Bottom Sync Percentage + Segmented Bar
                      AnimatedOpacity(
                        opacity: showSyncBar ? 1.0 : 0.0,
                        duration: const Duration(milliseconds: 280),
                        child: Column(
                          children: [
                            Text(
                              '$pct%',
                              style: const TextStyle(
                                fontSize: 30,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.8,
                                color: StrideColors.white,
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            ),
                            const SizedBox(height: 12),
                            SegmentedStrideBar(
                              progress: t,
                              segments: 8,
                              height: 10,
                            ),
                            const SizedBox(height: 14),
                            Text(
                              showBrand
                                  ? 'READY • STEP SENSOR ACTIVE'
                                  : 'SYNCING STEP SENSOR',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 2.0,
                                color: showBrand
                                    ? StrideColors.volt
                                    : StrideColors.inkMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 44),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
