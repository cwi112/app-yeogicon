import 'package:yeogicon/core/theme/app_colors.dart';
import 'package:yeogicon/core/ui.dart';

/// 글자 스타일. 화면·컴포넌트는 글자 크기·굵기를 직접 쓰지 않고 여기서만 가져온다.
///
/// 모든 스타일은 줄 높이의 남는 공간을 글자 위아래에 똑같이 나눠(leadingDistribution.even)
/// 버튼·배지·아이콘 옆에서 글자가 위나 아래로 쏠리지 않게 한다.
abstract final class AppTextStyles {
  /// pubspec.yaml의 fonts family 이름과 같아야 한다. 굵기는 400·500·600·700 파일만 있다.
  static const String fontFamily = 'Pretendard';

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

  /// 15 카드 안 상품명, 목록 항목 이름
  static final itemTitle = _base.copyWith(fontWeight: FontWeight.w600);

  /// 13 남은 날 알약(D-3) 글자
  static final pill = _base.copyWith(fontSize: 13, fontWeight: FontWeight.w700, fontFeatures: _tabular);

  /// 18 절취선 탭의 개수 숫자
  static final stubCount = _base.copyWith(
    fontSize: 18,
    fontWeight: FontWeight.w700,
    height: 1.15,
    fontFeatures: _tabular,
  );

  /// 12 절취선 탭의 이름
  static final stubLabel = _base.copyWith(fontSize: 12, fontWeight: FontWeight.w600, height: 1.3);

  /// 14 목록 묶음 머리 ("이번 주")
  static final groupTitle = _base.copyWith(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.ink2);

  /// 16 입력칸 값
  static final field = _base.copyWith(fontSize: 16, fontWeight: FontWeight.w600);

  /// 12.5 입력칸 위 이름표
  static final fieldLabel = _base.copyWith(
    fontSize: 12.5,
    fontWeight: FontWeight.w600,
    color: AppColors.muted,
    height: 1.3,
  );

  /// 20 아래에서 올라오는 창의 제목 (날짜 고르기)
  static final sheetSubtitle = _base.copyWith(fontSize: 20, fontWeight: FontWeight.w700, letterSpacing: -0.4);

  /// 17 달력의 "2026년 12월"
  static final monthTitle = _base.copyWith(fontSize: 17, fontWeight: FontWeight.w700);

  /// 15 달력 날짜 숫자
  static final calendarDay = _base.copyWith(fontSize: 15, height: 1.2, fontFeatures: _tabular);

  /// 16 버튼 글자
  static final button = _base.copyWith(fontSize: 16, fontWeight: FontWeight.w700);

  /// 56 바코드 화면의 남은 날 큰 숫자
  static final hugeNumber = _base.copyWith(
    fontSize: 56,
    fontWeight: FontWeight.w700,
    height: 1,
    letterSpacing: -2.2,
    fontFeatures: _tabular,
  );

  /// 26 바코드 화면 상품명
  static final ticketTitle = _base.copyWith(
    fontSize: 26,
    fontWeight: FontWeight.w700,
    height: 1.25,
    letterSpacing: -0.8,
  );

  /// 24 확인 창 질문
  static final sheetTitle = _base.copyWith(
    fontSize: 24,
    fontWeight: FontWeight.w700,
    height: 1.35,
    letterSpacing: -0.7,
  );

  /// 17 탭, 작은 제목
  static final title = _base.copyWith(fontSize: 17, fontWeight: FontWeight.w700);

  /// 22 화면 제목, 상품명
  static final headline = _base.copyWith(fontSize: 22, fontWeight: FontWeight.w700, height: 1.3, letterSpacing: -0.5);

  /// 26 홈 첫 문장
  static final display = _base.copyWith(fontSize: 26, fontWeight: FontWeight.w700, height: 1.3, letterSpacing: -0.6);

  /// 20 로고 글자
  static final logo = _base.copyWith(fontSize: 20, fontWeight: FontWeight.w700, letterSpacing: -0.6);

  /// 30 쿠폰 떼는 부분의 남은 날 숫자
  static final stubNumber = _base.copyWith(
    fontSize: 30,
    fontWeight: FontWeight.w700,
    height: 1.1,
    letterSpacing: -1,
    fontFeatures: _tabular,
  );

  /// 40 바코드 화면의 남은 날
  static final bigNumber = _base.copyWith(
    fontSize: 40,
    fontWeight: FontWeight.w700,
    height: 1.1,
    letterSpacing: -1.5,
    fontFeatures: _tabular,
  );

  /// 17 바코드 번호
  static final barcodeNumber = _base.copyWith(
    fontSize: 17,
    fontWeight: FontWeight.w500,
    letterSpacing: 3,
    fontFeatures: _tabular,
  );
}
