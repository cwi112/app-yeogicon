import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:yeogicon/features/alerts/data/alert_center.dart';
import 'package:yeogicon/features/alerts/presentation/widgets/alert_preview.dart';
import 'package:yeogicon/features/gifticon/data/models/gifticon.dart';
import 'package:yeogicon/features/settings/data/app_settings.dart';
import 'package:yeogicon/shared/feedback/app_confirm_sheet.dart';
import 'package:yeogicon/shared/feedback/app_toast.dart';

/// 알림 허용 묻기
abstract final class AlertPermission {
  /// 처음 저장한 바로 뒤에 한 번 묻는다. 물었으면 true (저장 안내를 따로 띄우지 않게)
  static Future<bool> askAfterSave(Gifticon saved) async {
    final settings = Get.find<AppSettings>();
    final center = Get.find<AlertCenter>();
    if (settings.alertPrompted.value || !settings.expiryAlert.value || center.allowed.value) return false;
    final first = center.planOf([saved]).firstOrNull;
    if (first == null) return false; // 알릴 때가 이미 지난 기프티콘이면 다음에 묻는다

    settings.alertPrompted.value = true;
    final yes = await AppConfirmSheet.show(
      header: AlertPreview(alert: first),
      caption: '기프티콘을 저장했어요',
      title: '사라지기 전에 알려 드릴까요?',
      description: '${settings.alertDaysText} ${settings.alertTimeText}에 알려 드려요. 설정에서 언제든 바꿀 수 있어요.',
      confirmLabel: '알림 받기',
      cancelLabel: '나중에',
    );
    if (yes == true) await turnOn();
    return true;
  }

  /// 휴대폰의 허용 창을 띄운다. 전에 띄운 적이 있으면 다시 안 뜰 수 있어 휴대폰 설정으로 보낸다
  static Future<void> turnOn() async {
    final settings = Get.find<AppSettings>();
    if (settings.alertRequested.value) {
      await Geolocator.openAppSettings();
      return;
    }
    final ok = await Get.find<AlertCenter>().request();
    AppToast.show(ok ? '사라지기 전에 알려 드릴게요' : '설정에서 언제든 켤 수 있어요');
  }
}
