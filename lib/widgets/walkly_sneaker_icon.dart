import 'package:material_ui/material_ui.dart';

/// Crisp custom-drawn running sneaker icon matching the Walkly UI preview.
class WalklySneakerIcon extends StatelessWidget {
  const WalklySneakerIcon({
    super.key,
    this.size = 32,
    this.color = const Color(0xFF18181B),
    this.accentColor = const Color(0xFFFF5E3A),
  });

  final double size;
  final Color color;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: _SneakerPainter(color: color, accentColor: accentColor),
    );
  }
}

class _SneakerPainter extends CustomPainter {
  _SneakerPainter({required this.color, required this.accentColor});

  final Color color;
  final Color accentColor;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final upperPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.075
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final accentPaint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.08
      ..strokeCap = StrokeCap.round;

    // Sneaker upper silhouette
    final body = Path()
      ..moveTo(w * 0.14, h * 0.66)
      ..lineTo(w * 0.14, h * 0.44)
      ..quadraticBezierTo(w * 0.16, h * 0.28, w * 0.28, h * 0.25)
      ..quadraticBezierTo(w * 0.36, h * 0.38, w * 0.48, h * 0.36)
      ..lineTo(w * 0.54, h * 0.31)
      ..quadraticBezierTo(w * 0.62, h * 0.43, w * 0.74, h * 0.46)
      ..quadraticBezierTo(w * 0.88, h * 0.49, w * 0.89, h * 0.62)
      ..lineTo(w * 0.89, h * 0.66)
      ..close();

    canvas.drawPath(body, upperPaint);

    // Sleek midsole base
    canvas.drawLine(
      Offset(w * 0.12, h * 0.76),
      Offset(w * 0.89, h * 0.76),
      accentPaint,
    );

    // Subtle laces ticks
    final lacePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.06
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(w * 0.56, h * 0.41),
      Offset(w * 0.61, h * 0.36),
      lacePaint,
    );
    canvas.drawLine(
      Offset(w * 0.63, h * 0.45),
      Offset(w * 0.68, h * 0.41),
      lacePaint,
    );
  }

  @override
  bool shouldRepaint(covariant _SneakerPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.accentColor != accentColor;
}
