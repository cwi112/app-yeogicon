/// 화면 주소 모음. 새 화면: 여기에 이름 추가 → app_pages.dart에 basePage 한 줄 추가
abstract final class Routes {
  /// 하단 탭이 있는 첫 화면 (내 기프티콘 · 주변 매장 · 설정)
  static const shell = '/';

  /// 바코드 보기. arguments: 기프티콘 id(String)
  static const gifticonDetail = '/gifticon/detail';

  /// 받은 알림
  static const alerts = '/alerts';

  /// 기프티콘 추가
  static const gifticonAdd = '/gifticon/add';

  /// 기프티콘 수정 (추가와 같은 화면). arguments: 기프티콘 id(String), 결과: GifticonEditResult 또는 null
  static const gifticonEdit = '/gifticon/edit';
}
