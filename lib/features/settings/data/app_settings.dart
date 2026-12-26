import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yeogicon/core/utils/date_text.dart';

/// 앱 설정 값. 앱이 켜질 때 한 번 만들고 여러 화면이 함께 본다 (설정 탭에서 바꾸고, 바코드 화면 등에서 읽는다)
///
/// 휴대폰에 저장해서(shared_preferences) 앱을 다시 켜도 그대로다. 휴대폰 밖으로는 보내지 않는다.
/// 값을 바꾸면([RxBool.value]) 바로 저장된다.
class AppSettings {
  AppSettings(this._prefs) {
    _keep(brightenBarcode, 'brighten_barcode');
    _keep(expiryAlert, 'expiry_alert');
    _keep(alertPrompted, 'alert_prompted');
    _keep(alertRequested, 'alert_requested');

    final days = _prefs.getStringList('alert_days')?.map(int.tryParse).nonNulls.toList();
    if (days != null && days.isNotEmpty) alertDays.value = days;
    alertDays.listen((v) => _prefs.setStringList('alert_days', [for (final d in v) '$d']));
    alertMinutes.value = _prefs.getInt('alert_minutes') ?? alertMinutes.value;
    alertMinutes.listen((v) => _prefs.setInt('alert_minutes', v));
  }

  final SharedPreferences _prefs;

  /// 바코드 화면을 열면 화면을 가장 밝게 (매장 스캐너가 잘 읽게)
  final brightenBarcode = true.obs;

  /// 유효기간 만료 전 알림
  final expiryAlert = true.obs;

  /// 만료 며칠 전에 알릴지 (0은 당일). 적은 날부터
  final alertDays = Rx<List<int>>(const [0, 3]);

  /// 하루 중 알림 시각. 0시부터 센 분 (540 = 오전 9:00)
  final alertMinutes = (9 * 60).obs;

  /// 첫 저장 뒤 "알려 드릴까요?"를 보여 줬는지. 한 번만 묻는다
  final alertPrompted = false.obs;

  /// 휴대폰의 알림 허용 창을 띄운 적이 있는지. 있으면 다음부터는 휴대폰 설정에서 켜야 한다
  final alertRequested = false.obs;

  /// 고를 수 있는 알림 시점
  static const alertDayChoices = [0, 1, 3, 7, 30];

  static String dayText(int days) => days == 0 ? '당일' : '$days일 전';

  /// 3일 전, 당일 (먼저 오는 것부터)
  String get alertDaysText => alertDays.value.reversed.map(dayText).join(', ');

  /// 오전 9:00
  String get alertTimeText => DateText.time(alertMinutes.value);

  /// 저장된 값이 있으면 불러오고(없으면 위 기본값), 이후 바뀔 때마다 저장한다
  void _keep(RxBool value, String key) {
    final saved = _prefs.getBool(key);
    if (saved != null) value.value = saved;
    value.listen((on) => _prefs.setBool(key, on));
  }
}
