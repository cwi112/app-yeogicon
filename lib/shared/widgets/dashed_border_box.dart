import 'package:yeogicon/core/ui.dart';

/// 둥근 사각형 점선 테두리. "여기에 놓거나 눌러서 고르세요" 같은 빈 자리에 쓴다.
class DashedBorderBox extends StatelessWidget {
  const DashedBorderBox({
    super.key,
    required this.child,
    required this.color,
    this.background,
    this.radius = 24,
    this.thickness = 2,
    this.dash = 6,
    this.gap = 5,
  });

  final Widget child;
  final Color color;
  final Color? background;
  final double radius;
  final double thickness;
  final double dash;
  final double gap;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(painter: _DashedRRectPainter(color, background, radius, thickness, dash, gap), child: child);
}

class _DashedRRectPainter extends CustomPainter {
  _DashedRRectPainter(this.color, this.background, this.radius, this.thickness, this.dash, this.gap);

  final Color color;
  final Color? background;
  final double radius;
  final double thickness;
  final double dash;
  final double gap;

  @override
  void paint(Canvas canvas, Size size) {
    final rrect = RRect.fromRectAndRadius((Offset.zero & size).deflate(thickness / 2), Radius.circular(radius));
    final bg = background;
    if (bg != null) canvas.drawRRect(rrect, Paint()..color = bg);

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = thickness;
    for (final metric in (Path()..addRRect(rrect)).computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += dash + gap) {
        canvas.drawPath(metric.extractPath(d, d + dash), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedRRectPainter old) => old.color != color || old.background != background;
}
