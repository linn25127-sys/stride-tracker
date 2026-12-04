import 'package:material_ui/material_ui.dart';

import '../state/stride_state.dart';
import '../theme/stride_theme.dart';

class LiveWalkScreen extends StatelessWidget {
  const LiveWalkScreen({super.key, required this.state});

  final StrideState state;

  String _formatClock(int totalSec) {
    final m = totalSec ~/ 60;
    final s = totalSec % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 16, 22, 114),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Massive Live Timer
          Text(
            _formatClock(state.walkSeconds),
            style: const TextStyle(
              fontSize: 64,
              fontWeight: FontWeight.w900,
              letterSpacing: -2.5,
              color: StrideColors.white,
              height: 0.98,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 18),

          // Live Pace & Live Step Count + Full-Bleed Stylized Volt Route
          Expanded(
            child: Stack(
              children: [
                // Full-bleed stylized Volt Lime route path
                Positioned.fill(
                  child: CustomPaint(
                    painter: _LiveRouteMapPainter(
                      progress: ((state.walkSteps % 4000) / 4000.0).clamp(
                        0.15,
                        1.0,
                      ),
                    ),
                  ),
                ),
                // Left Live Stats Overlay
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Live pace',
                      style: TextStyle(
                        fontSize: 13,
                        color: StrideColors.inkMuted,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          state.walkPaceLabel,
                          style: const TextStyle(
                            fontSize: 34,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -1.0,
                            color: StrideColors.white,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Text(
                          '/km',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: StrideColors.inkMuted,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Live step count',
                      style: TextStyle(
                        fontSize: 13,
                        color: StrideColors.inkMuted,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      formatSteps(state.walkSteps),
                      style: const TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -1.0,
                        color: StrideColors.white,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Bottom Controls: Reset • Big Tactile Volt PAUSE/START • +35 Test Step
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              GestureDetector(
                onTap: state.resetWalkSession,
                child: Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: StrideColors.graphite,
                    shape: BoxShape.circle,
                    border: Border.all(color: StrideColors.hairline),
                  ),
                  child: const Icon(
                    Icons.stop_rounded,
                    color: StrideColors.inkMuted,
                    size: 24,
                  ),
                ),
              ),
              const SizedBox(width: 24),
              GestureDetector(
                onTap: state.toggleWalkSession,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  width: 92,
                  height: 92,
                  decoration: BoxDecoration(
                    color: StrideColors.volt,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: StrideColors.volt.withValues(alpha: 0.28),
                        blurRadius: 24,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        state.walkRunning
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        color: StrideColors.inkOnVolt,
                        size: 32,
                      ),
                      Text(
                        state.walkRunning ? 'PAUSE' : 'START',
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.0,
                          color: StrideColors.inkOnVolt,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 24),
              GestureDetector(
                onTap: state.simulateWalkBurst,
                child: Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: StrideColors.graphite,
                    shape: BoxShape.circle,
                    border: Border.all(color: StrideColors.hairline),
                  ),
                  child: const Icon(
                    Icons.add_rounded,
                    color: StrideColors.volt,
                    size: 24,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LiveRouteMapPainter extends CustomPainter {
  _LiveRouteMapPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    // Subtle dark street grid background lines
    final roadPaint = Paint()
      ..color = StrideColors.hairline.withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    canvas.drawLine(
      Offset(size.width * 0.15, size.height * 0.95),
      Offset(size.width * 0.95, size.height * 0.12),
      roadPaint,
    );
    canvas.drawLine(
      Offset(size.width * 0.05, size.height * 0.55),
      Offset(size.width * 0.95, size.height * 0.72),
      roadPaint,
    );

    // Stylized Kinetic Volt Lime walking loop
    final route = Path()
      ..moveTo(size.width * 0.50, size.height * 0.88)
      ..lineTo(size.width * 0.24, size.height * 0.68)
      ..lineTo(size.width * 0.34, size.height * 0.56)
      ..lineTo(size.width * 0.56, size.height * 0.34)
      ..lineTo(size.width * 0.60, size.height * 0.20)
      ..lineTo(size.width * 0.80, size.height * 0.08)
      ..lineTo(size.width * 0.88, size.height * 0.18)
      ..lineTo(size.width * 0.62, size.height * 0.54)
      ..lineTo(size.width * 0.58, size.height * 0.64)
      ..lineTo(size.width * 0.68, size.height * 0.72)
      ..close();

    canvas.drawPath(
      route,
      Paint()
        ..color = StrideColors.volt.withValues(alpha: 0.18)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 12.0
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
    canvas.drawPath(
      route,
      Paint()
        ..color = StrideColors.volt
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5.0
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant _LiveRouteMapPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
