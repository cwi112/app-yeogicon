import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:getx_starter_kit/getx_starter_kit.dart';
import 'package:yeogicon/core/ui.dart';
import 'package:yeogicon/features/alerts/data/alert_center.dart';
import 'package:yeogicon/features/alerts/presentation/alert_permission.dart';
import 'package:yeogicon/features/alerts/presentation/widgets/alert_setting_sheets.dart';
import 'package:yeogicon/features/gifticon/data/repositories/gifticon_repository.dart';
import 'package:yeogicon/features/settings/data/app_settings.dart';
import 'package:yeogicon/shared/feedback/app_toast.dart';

/// 설정 탭의 상태와 동작
class SettingsViewModel extends BaseViewModel {
  SettingsViewModel(this._repository);

  final GifticonRepository _repository;

  /// 사용함으로 옮긴 기프티콘 수 (제때 쓴 것)
  int get usedCount => _repository.items.where((g) => g.isUsed).length;

  /// 쓰지 못하고 만료된 기프티콘 수
  int get expiredCount => _repository.items.where((g) => g.isExpired(_repository.today)).length;

  /// 켜고 끄는 설정 값 (앱 전체가 함께 본다)
  final AppSettings settings = Get.find();

  /// 하단 메뉴에서 설정 탭의 번호
  static const tab = 2;

  final AlertCenter alerts = Get.find();

  void setExpiryAlert(bool on) {
    settings.expiryAlert.value = on;
    if (on && !alerts.allowed.value) AlertPermission.turnOn();
  }

  Future<void> pickAlertDays() async {
    final days = await AlertDaysSheet.show(settings.alertDays.value);
    if (days != null) settings.alertDays.value = days;
  }

  Future<void> pickAlertTime() async {
    final minutes = await AlertTimeSheet.show(settings.alertMinutes.value);
    if (minutes != null) settings.alertMinutes.value = minutes;
  }

  void setBrightenBarcode(bool on) => settings.brightenBarcode.value = on;

  /// 아직 만들지 않은 메뉴
  void comingSoon() => AppToast.show('준비하고 있어요');

  /// 휴대폰 설정의 여기콘 화면 (위치 권한 켜고 끄기)
  Future<void> openAppSettings() => Geolocator.openAppSettings();

  void openLicenses() => showLicensePage(context: Get.context!, applicationName: '여기콘');
}
