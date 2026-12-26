import 'dart:async';

import 'package:get/get.dart';
import 'package:yeogicon/app/routes/app_routes.dart';
import 'package:yeogicon/core/ui.dart';
import 'package:yeogicon/features/alerts/data/alert_center.dart';
import 'package:yeogicon/features/gifticon/data/repositories/gifticon_repository.dart';
import 'package:yeogicon/features/gifticon/presentation/detail/gifticon_detail_view_model.dart';
import 'package:yeogicon/shared/feedback/app_toast.dart';

/// 휴대폰 알림을 눌렀을 때 갈 곳: 하나짜리는 그 바코드 화면, 여러 개는 받은 알림 화면
abstract final class AlertOpener {
  static Future<void> open(String? gifticonId) async {
    // 꺼져 있던 앱을 알림으로 켰으면 첫 화면이 그려질 때까지 기다린다
    while (Get.key.currentState == null) {
      await WidgetsBinding.instance.endOfFrame;
    }
    final route = Get.currentRoute;
    if (route == Routes.gifticonAdd || route == Routes.gifticonEdit) {
      // 적던 내용을 잃지 않게 화면을 바꾸지 않는다
      return AppToast.show('적던 것을 마치면 홈의 종 버튼에서 알림을 볼 수 있어요');
    }

    if (gifticonId != null && Get.find<GifticonRepository>().find(gifticonId) != null) {
      unawaited(Get.find<AlertCenter>().markRead(gifticonId: gifticonId));
      if (route == Routes.gifticonDetail) {
        Get.until((r) => r.settings.name == Routes.gifticonDetail); // 위에 떠 있는 창만 닫는다
        Get.find<GifticonDetailViewModel>().show(gifticonId);
      } else {
        await Get.toNamed(Routes.gifticonDetail, arguments: gifticonId);
      }
      return;
    }

    Get.until((r) => r.settings.name == Routes.alerts || r.settings.name == Routes.shell);
    if (Get.currentRoute != Routes.alerts) await Get.toNamed(Routes.alerts);
  }
}
