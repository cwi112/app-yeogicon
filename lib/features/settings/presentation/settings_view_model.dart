import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:getx_starter_kit/getx_starter_kit.dart';
import 'package:yeogicon/core/ui.dart';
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

  // ── 알림 (지금은 메뉴만: 실제 알림은 아직 보내지 않는다) ──

  /// 만료 알림을 언제 보낼지 (보여 주기용 기본값)
  final expiryTiming = '3일 전, 당일';

  /// 하루 중 알림 시각 (보여 주기용 기본값)
  final alertTime = '오전 9:00';

  void setExpiryAlert(bool on) => settings.expiryAlert.value = on;

  void setNearbyAlert(bool on) => settings.nearbyAlert.value = on;

  void setBrightenBarcode(bool on) => settings.brightenBarcode.value = on;

  /// 아직 만들지 않은 메뉴
  void comingSoon() => AppToast.show('준비하고 있어요');

  /// 휴대폰 설정의 여기콘 화면 (위치 권한 켜고 끄기)
  Future<void> openAppSettings() => Geolocator.openAppSettings();

  void openLicenses() => showLicensePage(context: Get.context!, applicationName: '여기콘');
}
