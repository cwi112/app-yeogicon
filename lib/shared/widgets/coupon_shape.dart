import 'package:yeogicon/core/theme/app_colors.dart';
import 'package:yeogicon/core/ui.dart';
import 'package:yeogicon/shared/widgets/dashed_line.dart';

/// 절취선으로 두 부분이 나뉜 쿠폰 모양. 절취선 양 끝에 반원 홈이 파인다.
///
/// - [direction]이 horizontal이면 왼쪽 [first] | 오른쪽 [second] (목록 카드)
/// - vertical이면 위 [first] / 아래 [second] (바코드 화면)
///
/// horizontal일 때는 두 부분의 높이를 맞추기 위해 IntrinsicHeight를 쓴다.
class CouponShape extends StatelessWidget {
  const CouponShape({
    super.key,
    required this.first,
    required this.second,
    this.direction = Axis.horizontal,
    this.firstColor = AppColors.paper,
    this.secondColor = AppColors.paper,
    this.radius = 14,
    this.notchRadius = 8,
    this.dashColor = AppColors.line,
  });

  final Widget first;
  final Widget second;
  final Axis direction;
  final Color firstColor;
  final Color secondColor;
  final double radius;
  final double notchRadius;
  final Color dashColor;

  @override
  Widget build(BuildContext context) {
    final horizontal = direction == Axis.horizontal;
    final flex = Flex(
      direction: direction,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _half(first, firstColor, horizontal ? AxisDirection.right : AxisDirection.down, expand: horizontal),
        DashedLine(
          axis: horizontal ? Axis.vertical : Axis.horizontal,
          color: dashColor,
          background: AppColors.paper,
          inset: notchRadius,
        ),
        _half(second, secondColor, horizontal ? AxisDirection.left : AxisDirection.up),
      ],
    );
    return horizontal ? IntrinsicHeight(child: flex) : flex;
  }

  Widget _half(Widget child, Color color, AxisDirection cutEdge, {bool expand = false}) {
    final clipped = ClipPath(
      clipper: _HalfCouponClipper(cutEdge: cutEdge, radius: radius, notchRadius: notchRadius),
      child: ColoredBox(color: color, child: child),
    );
    return expand ? Expanded(child: clipped) : clipped;
  }
}

/// 한쪽 모서리 변([cutEdge])이 절취선인 반쪽. 그 변의 양 끝을 4분의 1 원만큼 파낸다.
class _HalfCouponClipper extends CustomClipper<Path> {
  _HalfCouponClipper({required this.cutEdge, required this.radius, required this.notchRadius});

  final AxisDirection cutEdge;
  final double radius;
  final double notchRadius;

  @override
  Path getClip(Size size) {
    final r = Radius.circular(radius);
    final rect = Offset.zero & size;
    final rrect = switch (cutEdge) {
      AxisDirection.right => RRect.fromRectAndCorners(rect, topLeft: r, bottomLeft: r),
      AxisDirection.left => RRect.fromRectAndCorners(rect, topRight: r, bottomRight: r),
      AxisDirection.down => RRect.fromRectAndCorners(rect, topLeft: r, topRight: r),
      AxisDirection.up => RRect.fromRectAndCorners(rect, bottomLeft: r, bottomRight: r),
    };
    final notches = switch (cutEdge) {
      AxisDirection.right => [Offset(size.width, 0), Offset(size.width, size.height)],
      AxisDirection.left => [Offset.zero, Offset(0, size.height)],
      AxisDirection.down => [Offset(0, size.height), Offset(size.width, size.height)],
      AxisDirection.up => [Offset.zero, Offset(size.width, 0)],
    };
    final holes = Path();
    for (final c in notches) {
      holes.addOval(Rect.fromCircle(center: c, radius: notchRadius));
    }
    return Path.combine(PathOperation.difference, Path()..addRRect(rrect), holes);
  }

  @override
  bool shouldReclip(_HalfCouponClipper old) =>
      old.cutEdge != cutEdge || old.radius != radius || old.notchRadius != notchRadius;
}
