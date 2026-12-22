import 'package:getx_starter_kit/getx_starter_kit.dart';
import 'package:yeogicon/core/theme/app_colors.dart';
import 'package:yeogicon/core/theme/app_text_styles.dart';
import 'package:yeogicon/core/ui.dart';
import 'package:yeogicon/features/gifticon/data/models/gifticon.dart';
import 'package:yeogicon/features/gifticon/presentation/widgets/shop_logo.dart';

/// 어떤 기프티콘 이야기인지 보여 주는 작은 회색 카드 (확인 창 위쪽)
class GifticonMiniCard extends StatelessWidget {
  const GifticonMiniCard({super.key, required this.gifticon, this.caption});

  final Gifticon gifticon;

  /// 상품명 위 작은 글자. 없으면 교환처
  final String? caption;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(color: AppColors.canvas, borderRadius: BorderRadius.circular(18)),
      child: Row(
        children: [
          ShopLogo(category: gifticon.category, shop: gifticon.shop, size: 40),
          const Width(12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  caption ?? gifticon.shop,
                  style: AppTextStyles.caption,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(gifticon.name, style: AppTextStyles.itemTitle, maxLines: 1, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
