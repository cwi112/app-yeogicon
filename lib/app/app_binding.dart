import 'dart:async';

import 'package:get/get.dart';
import 'package:getx_starter_kit/getx_starter_kit.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yeogicon/core/database/app_database.dart';
import 'package:yeogicon/core/ui.dart';
import 'package:yeogicon/features/alerts/data/alert_center.dart';
import 'package:yeogicon/features/alerts/data/alert_phone.dart';
import 'package:yeogicon/features/alerts/presentation/alert_opener.dart';
import 'package:yeogicon/features/gifticon/data/repositories/gifticon_repository.dart';
import 'package:yeogicon/features/settings/data/app_settings.dart';

/// 앱이 켜질 때 한 번 등록하고 앱이 끝날 때까지 쓰는 것들 (여러 화면이 함께 쓰는 설정, 만료 알림).
/// 기프티콘 저장소는 DB를 먼저 읽어야 해서 main에서 등록한다
class AppBinding extends BaseBinding {
  @override
  void dependencies() {
    put(AppSettings(Get.find<SharedPreferences>()), permanent: true);

    final alerts = AlertCenter(
      Get.find<GifticonRepository>(),
      Get.find<AppSettings>(),
      Get.find<AppDatabase>(),
      Get.find<AlertPhone>(),
    );
    put(alerts, permanent: true);
    unawaited(alerts.start(onOpen: AlertOpener.open));
    AppLifecycleListener(onResume: alerts.onResumed);
  }
}
