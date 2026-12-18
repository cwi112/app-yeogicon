import 'package:getx_starter_kit/getx_starter_kit.dart';
import 'package:yeogicon/core/theme/app_colors.dart';
import 'package:yeogicon/core/theme/app_dimens.dart';
import 'package:yeogicon/core/theme/app_shadows.dart';
import 'package:yeogicon/core/theme/app_text_styles.dart';
import 'package:yeogicon/core/ui.dart';
import 'package:yeogicon/core/utils/date_text.dart';
import 'package:yeogicon/features/gifticon/data/models/gifticon.dart';
import 'package:yeogicon/features/gifticon/presentation/widgets/dday_pill.dart';
import 'package:yeogicon/features/gifticon/presentation/widgets/shop_logo.dart';

/// 홈 목록의 묶음: 위에 "이번 주 3개" 같은 머리, 아래 흰 카드 한 장에 기프티콘 줄을 모은다.
/// [title]이 없으면 머리 없이 카드만
class GifticonGroupCard extends StatelessWidget {
  const GifticonGroupCard({super.key, this.title, required this.items, required this.today, required this.onTap});

  final String? title;
  final List<Gifticon> items;
  final DateTime today;
  final ValueChanged<Gifticon> onTap;

  @override
  Widget build(BuildContext context) {
    final head = title;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (head != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(2, 22, 2, 10),
            child: Row(
              children: [
                Expanded(child: Text(head, style: AppTextStyles.groupTitle)),
                Text('${items.length}개', style: AppTextStyles.caption),
              ],
            ),
          ),
        DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppDimens.radiusTicket),
            boxShadow: AppShadows.card,
          ),
          child: Material(
            color: AppColors.paper,
            borderRadius: BorderRadius.circular(AppDimens.radiusTicket),
            clipBehavior: Clip.antiAlias,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(
                children: [
                  for (var i = 0; i < items.length; i++) ...[
                    if (i > 0)
                      const Divider(height: 1, thickness: 1, indent: 16, endIndent: 16, color: AppColors.divider),
                    _Row(gifticon: items[i], today: today, onTap: () => onTap(items[i])),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// 한 줄: 종류 로고 · 교환처/상품명 · 남은 날 알약
class _Row extends StatelessWidget {
  const _Row({required this.gifticon, required this.today, required this.onTap});

  final Gifticon gifticon;
  final DateTime today;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final inactive = !gifticon.isUsable(today);
    final date = '${DateText.monthDayOrYear(gifticon.expiresAt, today)}까지';
    return Semantics(
      button: true,
      label: '${gifticon.shop} ${gifticon.name}, ${DdayPill.textOf(gifticon, today)}, $date',
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Opacity(
                opacity: inactive ? 0.45 : 1,
                child: ShopLogo(category: gifticon.category, shop: gifticon.shop),
              ),
              const Width(13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(gifticon.shop, style: AppTextStyles.caption, maxLines: 1, overflow: TextOverflow.ellipsis),
                    Text(
                      gifticon.name,
                      style: AppTextStyles.itemTitle.copyWith(color: inactive ? AppColors.muted : AppColors.primary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const Width(10),
              DdayPill(gifticon: gifticon, today: today),
            ],
          ),
        ),
      ),
    );
  }
}
