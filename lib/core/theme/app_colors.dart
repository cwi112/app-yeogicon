import 'package:yeogicon/core/ui.dart';

/// 앱 색. 화면·컴포넌트는 색 값을 직접 쓰지 않고 여기서만 가져온다. (시안 v2 기준)
abstract final class AppColors {
  /// 주요 색: 짙은 남색. 주요 버튼, 본문 글자
  static const primary = Color(0xFF17202E);

  /// 보조 대표색: 상품권 초록. 로고, 위치, 기한 여유
  static const brand = Color(0xFF0F9D74);
  static const brandSoft = Color(0xFFE2F5EE);

  static const paper = Color(0xFFFFFFFF);
  static const canvas = Color(0xFFEEF1F4);
  static const line = Color(0xFFE3E7EC);
  static const muted = Color(0xFF7C8594);

  /// 입력칸 예시 글자 (실제 값과 헷갈리지 않게 muted보다 옅게)
  static const placeholder = Color(0xFFADB4BE);

  /// 흰 카드 안의 꺼진 부분 (사용함·기한 지남 쿠폰의 떼는 부분)
  static const paperDim = Color(0xFFF5F7F9);

  /// 남은 날 색: 3일 이하
  static const urgent = Color(0xFFE5392E);
  static const urgentSoft = Color(0xFFFDE8E6);

  /// 남은 날 색: 7일 이하
  static const soon = Color(0xFFC98500);
  static const soonSoft = Color(0xFFFFF3D6);

  /// 기프티콘 종류별 로고 색 (글자색, 바탕색)
  static const pink = Color(0xFFB83C68);
  static const pinkSoft = Color(0xFFFCE8EF);
  static const orange = Color(0xFFB5601A);
  static const orangeSoft = Color(0xFFFFF1E2);
  static const blue = Color(0xFF2F5FB3);
  static const blueSoft = Color(0xFFE7EFFC);
}
