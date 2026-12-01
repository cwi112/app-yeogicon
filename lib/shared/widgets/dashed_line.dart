import 'package:yeogicon/core/ui.dart';

/// 점선. [axis]가 vertical이면 세로선, horizontal이면 가로선
///
/// [background]를 주면 선 뒤를 그 색으로 채운다. 양 끝 [inset]만큼은 비워서
/// 쿠폰 반원 홈 자리에 선이 겹치지 않게 한다.
class DashedLine extends StatelessWidget {
  const DashedLine({
    super.key,
    required this.axis,
    required this.color,
    this.background,
    this.thickness = 1.5,
    this.dash = 5,
    this.gap = 4,
    this.inset = 0,
  });

  final Axis axis;
  final Color color;
  final Color? background;
  final double thickness;
  final double dash;
  final double gap;
  final double inset;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: axis == Axis.vertical ? thickness : double.infinity,
      height: axis == Axis.horizontal ? thickness : double.infinity,
      child: CustomPaint(
        painter: _DashedLinePainter(axis, color, background, dash, gap, inset),
      ),
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  _DashedLinePainter(this.axis, this.color, this.background, this.dash, this.gap, this.inset);

  final Axis axis;
  final Color color;
  final Color? background;
  final double dash;
  final double gap;
  final double inset;

  @override
  void paint(Canvas canvas, Size size) {
    final vertical = axis == Axis.vertical;
    final length = vertical ? size.height : size.width;
    final thick = vertical ? size.width : size.height;

    Rect segment(double start, double end) =>
        vertical ? Rect.fromLTWH(0, start, thick, end - start) : Rect.fromLTWH(start, 0, end - start, thick);

    final bg = background;
    if (bg != null) canvas.drawRect(segment(inset, length - inset), Paint()..color = bg);

    final paint = Paint()..color = color;
    for (var p = inset + gap; p < length - inset - gap; p += dash + gap) {
      canvas.drawRect(segment(p, (p + dash).clamp(0, length - inset - gap)), paint);
    }
  }

  @override
  bool shouldRepaint(_DashedLinePainter old) =>
      old.color != color || old.background != background || old.axis != axis || old.inset != inset;
}
