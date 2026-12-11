import 'package:yeogicon/core/theme/app_colors.dart';
import 'package:yeogicon/core/ui.dart';
import 'package:yeogicon/features/gifticon/data/models/gifticon.dart';

/// 남은 날에 따른 색·문구. 목록 카드, 바코드 화면, 2주 막대가 같은 규칙을 쓴다.
enum ExpiryStyle {
  /// 7일 이하 (빨강)
  urgent(AppColors.urgent, AppColors.urgentSoft),

  /// 14일 이하 (주황)
  soon(AppColors.soon, AppColors.soonSoft),

  /// 여유 (회색)
  relaxed(AppColors.ink2, AppColors.canvas),

  /// 사용함 또는 만료
  inactive(AppColors.muted, AppColors.paperDim);

  const ExpiryStyle(this.color, this.softColor);

  final Color color;
  final Color softColor;

  static ExpiryStyle fromDaysLeft(int days) => switch (days) {
    <= 7 => urgent,
    <= 14 => soon,
    _ => relaxed,
  };

  static ExpiryStyle of(Gifticon g, DateTime today) => g.isUsable(today) ? fromDaysLeft(g.daysLeft(today)) : inactive;
}
