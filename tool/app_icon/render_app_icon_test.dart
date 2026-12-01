// 앱 아이콘 원본(PNG 1024)을 코드로 그린다. 색·모양을 바꿀 때만 실행한다.
//
//   fvm flutter test tool/app_icon/render_app_icon_test.dart
//   fvm dart run flutter_launcher_icons
//
// 만든 파일: assets/icon/app_icon.png (iOS·안드로이드 기본), assets/icon/app_icon_foreground.png (안드로이드 적응형 전경)
// 새로 만들면 _shared/projects/app-yeogicon/icon/ 에도 복사해 둔다.
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';

const size = 1024.0;
const navy = ui.Color(0xFF17202E); // AppColors.primary
const green = ui.Color(0xFF0F9D74); // AppColors.brand
const white = ui.Color(0xFFFFFFFF);
const dash = ui.Color(0xFFE3E7EC); // AppColors.line

/// 쿠폰 한 장: 왼쪽 흰 몸통에 위치 핀(여기), 절취선 오른쪽은 초록 떼는 부분
void paintCoupon(ui.Canvas canvas, {required double scale}) {
  const w = 680.0, h = 420.0, r = 64.0, notch = 46.0, stub = 210.0;
  canvas
    ..save()
    ..translate(size / 2, size / 2)
    ..rotate(-8 * math.pi / 180)
    ..scale(scale);

  final rect = ui.Rect.fromCenter(center: ui.Offset.zero, width: w, height: h);
  final cutX = rect.right - stub;
  final body = ui.Path()..addRRect(ui.RRect.fromRectAndRadius(rect, const ui.Radius.circular(r)));
  final holes = ui.Path()
    ..addOval(ui.Rect.fromCircle(center: ui.Offset(cutX, rect.top), radius: notch))
    ..addOval(ui.Rect.fromCircle(center: ui.Offset(cutX, rect.bottom), radius: notch));
  final coupon = ui.Path.combine(ui.PathOperation.difference, body, holes);

  // 흰 몸통
  canvas
    ..save()
    ..clipPath(coupon)
    ..drawRect(rect, ui.Paint()..color = white)
    // 초록 떼는 부분
    ..drawRect(ui.Rect.fromLTRB(cutX, rect.top, rect.right, rect.bottom), ui.Paint()..color = green)
    ..restore();

  // 절취선 (홈 사이만)
  final dashPaint = ui.Paint()..color = dash;
  for (var y = rect.top + notch + 18; y < rect.bottom - notch - 18; y += 44) {
    canvas.drawRRect(
      ui.RRect.fromRectAndRadius(ui.Rect.fromLTWH(cutX - 6, y, 12, 26), const ui.Radius.circular(6)),
      dashPaint,
    );
  }

  // 위치 핀: 몸통 가운데
  final pinCenter = ui.Offset((rect.left + cutX) / 2, -14);
  const pr = 82.0;
  final head = ui.Path()..addOval(ui.Rect.fromCircle(center: pinCenter, radius: pr));
  final tip = ui.Path()
    ..moveTo(pinCenter.dx - pr * 0.80, pinCenter.dy + pr * 0.60)
    ..quadraticBezierTo(pinCenter.dx - pr * 0.30, pinCenter.dy + pr * 1.30, pinCenter.dx, pinCenter.dy + pr * 1.75)
    ..quadraticBezierTo(pinCenter.dx + pr * 0.30, pinCenter.dy + pr * 1.30, pinCenter.dx + pr * 0.80, pinCenter.dy + pr * 0.60)
    ..lineTo(pinCenter.dx, pinCenter.dy)
    ..close();
  final pin = ui.Path.combine(ui.PathOperation.union, head, tip);
  final hole = ui.Path()..addOval(ui.Rect.fromCircle(center: pinCenter, radius: pr * 0.40));
  canvas.drawPath(ui.Path.combine(ui.PathOperation.difference, pin, hole), ui.Paint()..color = navy);

  canvas.restore();
}

Future<void> save(String path, void Function(ui.Canvas) draw) async {
  final recorder = ui.PictureRecorder();
  draw(ui.Canvas(recorder));
  final image = await recorder.endRecording().toImage(size.toInt(), size.toInt());
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  File(path)
    ..createSync(recursive: true)
    ..writeAsBytesSync(data!.buffer.asUint8List());
}

void main() {
  test('앱 아이콘 그리기', () async {
    // iOS·안드로이드 기본: 남색 바탕 꽉 채움 (iOS는 투명 금지)
    await save('assets/icon/app_icon.png', (c) {
      c.drawRect(const ui.Rect.fromLTWH(0, 0, size, size), ui.Paint()..color = navy);
      paintCoupon(c, scale: 1);
    });
    // 안드로이드 적응형 전경: 투명 바탕. 기기마다 원·둥근 사각으로 잘리므로 가운데 66% 안에 들게 줄인다
    await save('assets/icon/app_icon_foreground.png', (c) => paintCoupon(c, scale: 0.78));
  });
}
