import 'package:yeogicon/core/theme/app_colors.dart';
import 'package:yeogicon/core/ui.dart';

/// 글자 스타일. 화면·컴포넌트는 글자 크기·굵기를 직접 쓰지 않고 여기서만 가져온다.
///
/// 모든 스타일은 줄 높이의 남는 공간을 글자 위아래에 똑같이 나눠(leadingDistribution.even)
/// 버튼·배지·아이콘 옆에서 글자가 위나 아래로 쏠리지 않게 한다.
abstract final class AppTextStyles {
  /// pubspec.yaml의 fonts family 이름과 같아야 한다. 가변 글꼴이라 fontWeight만 바꾸면 굵기가 바뀐다.
  static const String fontFamily = 'NotoSansKR';

  static const _base = TextStyle(
    fontFamily: fontFamily,
    color: AppColors.primary,
    fontSize: 15,
    fontWeight: FontWeight.w400,
    height: 1.4,
    letterSpacing: -0.2,
    leadingDistribution: TextLeadingDistribution.even,
  );

  static const _tabular = [FontFeature.tabularFigures()];

  /// 11 하단 탭 이름, 작은 표시
  static final tiny = _base.copyWith(fontSize: 11, fontWeight: FontWeight.w500);

  /// 12 보조 설명 (회색)
  static final caption = _base.copyWith(fontSize: 12, color: AppColors.muted);

  /// 13 항목 이름표, 짧은 안내
  static final label = _base.copyWith(fontSize: 13);

  /// 15 본문
  static final body = _base;
  static final bodyStrong = _base.copyWith(fontWeight: FontWeight.w500);

  /// 17 탭, 작은 제목
  static final title = _base.copyWith(fontSize: 17, fontWeight: FontWeight.w700);

  /// 22 화면 제목, 상품명
  static final headline = _base.copyWith(fontSize: 22, fontWeight: FontWeight.w700, height: 1.3, letterSpacing: -0.5);

  /// 26 홈 첫 문장
  static final display = _base.copyWith(fontSize: 26, fontWeight: FontWeight.w700, height: 1.3, letterSpacing: -0.6);

  /// 15 로고 글자
  static final logo = _base.copyWith(fontWeight: FontWeight.w900, letterSpacing: -0.3);

  /// 30 쿠폰 떼는 부분의 남은 날 숫자
  static final stubNumber = _base.copyWith(
    fontSize: 30, fontWeight: FontWeight.w900, height: 1.1, letterSpacing: -1, fontFeatures: _tabular);

  /// 40 바코드 화면의 남은 날
  static final bigNumber = _base.copyWith(
    fontSize: 40, fontWeight: FontWeight.w900, height: 1.1, letterSpacing: -1.5, fontFeatures: _tabular);

  /// 17 바코드 번호
  static final barcodeNumber = _base.copyWith(
    fontSize: 17, fontWeight: FontWeight.w500, letterSpacing: 3, fontFeatures: _tabular);
}
