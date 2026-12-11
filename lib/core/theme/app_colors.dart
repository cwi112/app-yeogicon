import 'package:yeogicon/core/ui.dart';

/// 앱 색. 화면·컴포넌트는 색 값을 직접 쓰지 않고 여기서만 가져온다. (시안 v5 기준)
abstract final class AppColors {
  /// 주요 색: 짙은 남색. 주요 버튼, 본문 글자
  static const primary = Color(0xFF17202E);

  /// 한 단계 옅은 글자: 묶음 제목, 보조 버튼 글자
  static const ink2 = Color(0xFF4A5465);

  /// 보조 대표색: 상품권 초록. 로고, 고른 탭 숫자, 위치
  static const brand = Color(0xFF0F9D74);
  static const brandSoft = Color(0xFFE3F5EE);

  static const paper = Color(0xFFFFFFFF);

  /// 화면 바탕 (연회색). 흰 카드를 이 위에 올린다
  static const canvas = Color(0xFFF1F3F6);

  /// 바탕보다 한 단계 짙은 홈: 절취선 탭의 바닥
  static const well = Color(0xFFE6E9EE);

  static const line = Color(0xFFE6E9EE);

  /// 카드 안 항목 사이 구분선 (line보다 옅게)
  static const divider = Color(0xFFF1F3F6);

  /// 절취선 점선
  static const perforation = Color(0xFFCDD3DB);

  static const muted = Color(0xFF8A93A2);

  /// 입력칸 예시 글자 (실제 값과 헷갈리지 않게 muted보다 옅게)
  static const placeholder = Color(0xFFB3BAC5);

  /// 흰 카드 안의 꺼진 부분 (사용함·만료 쿠폰)
  static const paperDim = Color(0xFFF5F7F9);

  /// 남은 날 색: 7일 이하 (빨강)
  static const urgent = Color(0xFFF0443A);
  static const urgentSoft = Color(0xFFFFECEA);

  /// 남은 날 색: 14일 이하 (주황)
  static const soon = Color(0xFFB86E00);
  static const soonSoft = Color(0xFFFFF3DC);

  /// 기프티콘 종류별 로고 바탕색 (흰 글자를 올린다)
  static const cafe = Color(0xFF1E7A5A);
  static const dessert = Color(0xFFD94F86);
  static const food = Color(0xFFE46A1F);
  static const store = Color(0xFF3866E0);
  static const other = Color(0xFF6B5BD2);
}
