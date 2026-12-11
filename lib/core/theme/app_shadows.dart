import 'package:flutter/painting.dart';

/// 앱 공통 그림자. 남색(primary) 기운의 옅은 그림자 두 겹: 넓게 퍼지는 것 + 가장자리를 잡아 주는 것
abstract final class AppShadows {
  /// 회색 바탕(canvas) 위 흰 카드: 홈 묶음 카드, 추가 화면 입력 묶음, 설정 카드
  static const card = [
    BoxShadow(color: Color(0x0F17202E), blurRadius: 20, offset: Offset(0, 6)),
    BoxShadow(color: Color(0x0A17202E), blurRadius: 3, offset: Offset(0, 1)),
  ];

  /// 지도처럼 복잡한 배경 위에 떠 있는 것: 매장 카드, 안내 띠, 버튼
  static const floating = [
    BoxShadow(color: Color(0x2417202E), blurRadius: 24, offset: Offset(0, 8)),
    BoxShadow(color: Color(0x1417202E), blurRadius: 4, offset: Offset(0, 1)),
  ];
}
