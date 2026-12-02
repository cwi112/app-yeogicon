import 'package:getx_starter_kit/getx_starter_kit.dart';
import 'package:yeogicon/core/theme/app_dimens.dart';
import 'package:yeogicon/core/theme/app_text_styles.dart';
import 'package:yeogicon/core/ui.dart';
import 'package:yeogicon/core/utils/date_text.dart';
import 'package:yeogicon/features/gifticon/data/models/gifticon.dart';
import 'package:yeogicon/features/gifticon/presentation/widgets/expiry_style.dart';
import 'package:yeogicon/features/gifticon/presentation/widgets/remaining_text.dart';
import 'package:yeogicon/features/gifticon/presentation/widgets/shop_logo.dart';
import 'package:yeogicon/shared/widgets/coupon_shape.dart';

/// 목록의 쿠폰 카드. 왼쪽은 상품 정보, 절취선 오른쪽 떼는 부분에 남은 날
class GifticonCouponCard extends StatelessWidget {
  const GifticonCouponCard({super.key, required this.gifticon, required this.today, required this.onTap});

  final Gifticon gifticon;
  final DateTime today;
  final VoidCallback onTap;

  static const double stubWidth = 76;

  @override
  Widget build(BuildContext context) {
    final style = ExpiryStyle.of(gifticon, today);
    return Semantics(
      button: true,
      label: '${gifticon.shop} ${gifticon.name}, ${_stubSemantics()}',
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: CouponShape(
          radius: AppDimens.radiusCoupon,
          notchRadius: AppDimens.notchSmall,
          secondColor: style.softColor,
          first: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                ShopLogo(category: gifticon.category),
                const Width(12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(gifticon.shop, style: AppTextStyles.caption, maxLines: 1, overflow: TextOverflow.ellipsis),
                      Text(gifticon.name,
                          style: AppTextStyles.bodyStrong, maxLines: 1, overflow: TextOverflow.ellipsis),
                      Text('${DateText.monthDayOrYear(gifticon.expiresAt, today)}까지', style: AppTextStyles.caption),
                    ],
                  ),
                ),
              ],
            ),
          ),
          second: SizedBox(width: stubWidth, child: _Stub(gifticon: gifticon, today: today, color: style.color)),
        ),
      ),
    );
  }

  String _stubSemantics() {
    if (gifticon.isUsed) return '사용함';
    final days = gifticon.daysLeft(today);
    if (days < 0) return '기한 지남';
    if (days == 0) return '오늘까지';
    return '${RemainingText.long(days)} 남음';
  }
}

/// 떼는 부분: 위 작은 이름표, 아래 큰 숫자(+작은 단위) 또는 짧은 말. 모두 가운데 정렬
///
/// 남은 날이 길면 개월·년으로 줄여 쓴다(RemainingText). 그래도 칸보다 길면 글자를 줄여 맞춘다.
class _Stub extends StatelessWidget {
  const _Stub({required this.gifticon, required this.today, required this.color});

  final Gifticon gifticon;
  final DateTime today;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final days = gifticon.daysLeft(today);
    final (String top, String main, String unit, bool isNumber) = switch (gifticon) {
      Gifticon(isUsed: true) => ('', '사용함', '', false),
      _ when days < 0 => ('기한', '지남', '', false),
      _ when days == 0 => ('오늘', '까지', '', false),
      _ => (RemainingText.stubLabel(days), RemainingText.short(days).$1, RemainingText.short(days).$2, true),
    };
    final mainStyle = (isNumber ? AppTextStyles.stubNumber : AppTextStyles.title).copyWith(color: color);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (top.isNotEmpty)
            Text(top, textAlign: TextAlign.center, style: AppTextStyles.tiny.copyWith(color: color)),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text.rich(
              TextSpan(children: [
                TextSpan(text: main),
                if (unit.isNotEmpty)
                  TextSpan(text: unit, style: AppTextStyles.label.copyWith(color: color, fontWeight: FontWeight.w700)),
              ]),
              textAlign: TextAlign.center,
              style: mainStyle,
            ),
          ),
        ],
      ),
    );
  }
}
