import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yeogicon/features/settings/data/app_settings.dart';

void main() {
  test('저장된 값이 없으면 기본값을 쓴다', () async {
    SharedPreferences.setMockInitialValues({});
    final settings = AppSettings(await SharedPreferences.getInstance());

    expect(settings.brightenBarcode.value, isTrue);
    expect(settings.expiryAlert.value, isTrue);
    expect(settings.alertDaysText, '3일 전, 당일');
    expect(settings.alertTimeText, '오전 9:00');
  });

  test('바꾼 값은 저장되어 앱을 다시 켜도(새로 만들어도) 그대로다', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final settings = AppSettings(prefs);

    settings.brightenBarcode.value = false;
    settings.alertDays.value = [0, 1, 30];
    settings.alertMinutes.value = 12 * 60 + 30;
    await Future<void>.delayed(Duration.zero); // 저장은 값이 바뀐 직후 비동기로 일어난다

    expect(prefs.getBool('brighten_barcode'), isFalse);
    final reopened = AppSettings(prefs);
    expect(reopened.brightenBarcode.value, isFalse);
    expect(reopened.expiryAlert.value, isTrue);
    expect(reopened.alertDaysText, '30일 전, 1일 전, 당일');
    expect(reopened.alertTimeText, '오후 12:30');
  });
}
