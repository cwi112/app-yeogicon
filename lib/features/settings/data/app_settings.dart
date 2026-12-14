import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 앱 설정 값. 앱이 켜질 때 한 번 만들고 여러 화면이 함께 본다 (설정 탭에서 바꾸고, 바코드 화면 등에서 읽는다)
///
/// 휴대폰에 저장해서(shared_preferences) 앱을 다시 켜도 그대로다. 휴대폰 밖으로는 보내지 않는다.
/// 값을 바꾸면([RxBool.value]) 바로 저장된다.
class AppSettings {
  AppSettings(this._prefs) {
    _keep(brightenBarcode, 'brighten_barcode');
    _keep(expiryAlert, 'expiry_alert');
    _keep(nearbyAlert, 'nearby_alert');
  }

  final SharedPreferences _prefs;

  /// 바코드 화면을 열면 화면을 가장 밝게 (매장 스캐너가 잘 읽게)
  final brightenBarcode = true.obs;

  /// 유효기간 만료 전 알림 (메뉴만 있고 알림은 아직 보내지 않는다)
  final expiryAlert = true.obs;

  /// 기프티콘을 쓸 수 있는 매장 근처에 오면 알림 (메뉴만 있고 알림은 아직 보내지 않는다)
  final nearbyAlert = false.obs;

  /// 저장된 값이 있으면 불러오고(없으면 위 기본값), 이후 바뀔 때마다 저장한다
  void _keep(RxBool value, String key) {
    final saved = _prefs.getBool(key);
    if (saved != null) value.value = saved;
    value.listen((on) => _prefs.setBool(key, on));
  }
}
