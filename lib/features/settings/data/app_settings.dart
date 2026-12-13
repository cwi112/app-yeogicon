import 'package:get/get.dart';

/// 앱 설정 값. 앱이 켜질 때 한 번 만들고 여러 화면이 함께 본다 (설정 탭에서 바꾸고, 바코드 화면 등에서 읽는다)
///
/// 아직 휴대폰에 저장하지 않아 앱을 다시 켜면 기본값으로 돌아간다. 기프티콘 저장 기능을 만들 때 같이 저장한다.
class AppSettings {
  /// 바코드 화면을 열면 화면을 가장 밝게 (매장 스캐너가 잘 읽게)
  final brightenBarcode = true.obs;

  /// 유효기간 만료 전 알림 (메뉴만 있고 알림은 아직 보내지 않는다)
  final expiryAlert = true.obs;

  /// 기프티콘을 쓸 수 있는 매장 근처에 오면 알림 (메뉴만 있고 알림은 아직 보내지 않는다)
  final nearbyAlert = false.obs;
}
