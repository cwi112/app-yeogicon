import 'package:yeogicon/core/theme/app_colors.dart';
import 'package:yeogicon/core/ui.dart';
import 'package:yeogicon/features/gifticon/data/models/gifticon.dart';

/// 남은 날에 따른 색·문구. 목록 카드, 바코드 화면, 2주 막대가 같은 규칙을 쓴다.
enum ExpiryStyle {
  /// 3일 이하
  urgent(AppColors.urgent, AppColors.urgentSoft),

  /// 7일 이하
  soon(AppColors.soon, AppColors.soonSoft),

  /// 여유
  relaxed(AppColors.brand, AppColors.brandSoft),

  /// 사용함 또는 기한 지남
  inactive(AppColors.muted, AppColors.paperDim);

  const ExpiryStyle(this.color, this.softColor);

  final Color color;
  final Color softColor;

  static ExpiryStyle fromDaysLeft(int days) => switch (days) {
        <= 3 => urgent,
        <= 7 => soon,
        _ => relaxed,
      };

  static ExpiryStyle of(Gifticon g, DateTime today) =>
      g.isUsable(today) ? fromDaysLeft(g.daysLeft(today)) : inactive;
}
