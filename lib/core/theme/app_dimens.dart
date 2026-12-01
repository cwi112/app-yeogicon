/// 여백·모서리·크기. 화면·컴포넌트는 숫자를 직접 쓰지 않고 여기서 가져온다.
abstract final class AppDimens {
  /// 화면 좌우 여백
  static const double pageGutter = 16;

  /// 큰 제목·첫 문장의 좌우 여백 (카드보다 살짝 안쪽)
  static const double textGutter = 20;

  static const double radiusCard = 16;
  static const double radiusCoupon = 14;
  static const double radiusTicket = 22;
  static const double radiusButton = 14;

  static const double buttonHeight = 54;
  static const double iconSize = 24;
  static const double iconSizeSmall = 18;

  /// 쿠폰 절취선 양 끝의 반원 홈 반지름
  static const double notchSmall = 8;
  static const double notchLarge = 12;
}
