import 'dart:math' as math;

import 'package:flutter_naver_map/flutter_naver_map.dart';
import 'package:yeogicon/core/theme/app_colors.dart';
import 'package:yeogicon/core/ui.dart';

/// 지도 위 "내 위치" 모양 (시안 v7 B): 남색 점 + 휴대폰이 향한 쪽 부채꼴.
///
/// 네이버 지도의 위치 표시(NLocationOverlay)에 그림만 바꿔 끼운다.
/// 점은 아이콘, 부채꼴은 보조 아이콘이고, 둘 다 휴대폰 방향(bearing)만큼 함께 돈다.
class MyLocationMarker {
  MyLocationMarker._(this.dot, this.cone);

  final NOverlayImage dot;
  final NOverlayImage cone;

  static const dotSize = Size(22, 22);
  static const coneSize = Size(64, 60);

  /// 위젯을 그림으로 바꿔 둔다. 지도가 준비된 뒤 한 번 부른다.
  static Future<MyLocationMarker> create(BuildContext context) async {
    final dot = await NOverlayImage.fromWidget(widget: const _Dot(), size: dotSize, context: context);
    if (!context.mounted) return MyLocationMarker._(dot, dot);
    final cone = await NOverlayImage.fromWidget(
      widget: CustomPaint(size: coneSize, painter: _ConePainter()),
      size: coneSize,
      context: context,
    );
    return MyLocationMarker._(dot, cone);
  }

  /// 위치 표시에 모양을 입힌다. 흐린 원은 점 둘레를 감싸는 후광.
  void applyTo(NLocationOverlay overlay) {
    overlay
      ..setIcon(dot)
      ..setIconSize(dotSize)
      ..setSubIcon(cone)
      ..setSubIconSize(coneSize)
      // 부채꼴의 꼭짓점(아래 가운데)이 점의 중심에 오게
      ..setSubAnchor(const NPoint(0.5, 1))
      ..setCircleRadius(28)
      ..setCircleColor(AppColors.primary.withValues(alpha: 0.10))
      ..setCircleOutlineWidth(0);
  }
}

/// 네이버 기본 위치 추적에 여기콘 모양을 입힌다.
///
/// 위치 받기·지도 따라가기는 기본 추적기를 그대로 쓰고, 그림 바꾸기만 직접 한다.
class YeogiconLocationTracker extends NDefaultMyLocationTracker {
  YeogiconLocationTracker({required this.marker, this.onLocated});

  final MyLocationMarker marker;

  /// 내 위치를 받을 때마다 (매장까지 거리 계산용)
  final ValueChanged<NLatLng>? onLocated;

  @override
  void onLocationChanged(
    NLatLng latLng,
    NLocationOverlay locationOverlay,
    NaverMapController controller,
    NLocationTrackingMode mode,
  ) {
    super.onLocationChanged(latLng, locationOverlay, controller, mode);
    onLocated?.call(latLng);
  }

  /// 기본 처리(super)는 부르지 않는다. 기본 처리는 모드가 바뀔 때마다 패키지의 파란 기본 그림을
  /// 다시 넣는데, 아이폰에서 오래 백그라운드에 있던 앱이 깨어날 때 그 그림을 못 읽으면
  /// 패키지 코드가 앱을 멈춘다 (1.4.4 충돌 기록). 끌 때는 숨기기만 하고, 켤 때는 여기콘 모양만 입힌다.
  @override
  void onChangeTrackingMode(NLocationOverlay locationOverlay, NLocationTrackingMode mode) {
    final on = mode != NLocationTrackingMode.none;
    if (on) marker.applyTo(locationOverlay);
    locationOverlay.setIsVisible(on);
  }
}

class _Dot extends StatelessWidget {
  const _Dot();

  @override
  Widget build(BuildContext context) => Center(
    child: Container(
      width: 20,
      height: 20,
      decoration: BoxDecoration(
        color: AppColors.primary,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.paper, width: 4),
        boxShadow: const [BoxShadow(color: Color(0x40000000), blurRadius: 3, offset: Offset(0, 1))],
      ),
    ),
  );
}

/// 위쪽으로 퍼지는 부채꼴. 꼭짓점은 아래 가운데, 위로 갈수록 옅어진다.
class _ConePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final apex = Offset(size.width / 2, size.height);
    const half = 30 * math.pi / 180;
    final rect = Rect.fromCircle(center: apex, radius: size.height);
    final path = Path()
      ..moveTo(apex.dx, apex.dy)
      ..arcTo(rect, -math.pi / 2 - half, half * 2, false)
      ..close();
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [AppColors.primary.withValues(alpha: 0.42), AppColors.primary.withValues(alpha: 0.0)],
      ).createShader(rect);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
