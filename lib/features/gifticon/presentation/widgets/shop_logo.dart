import 'package:yeogicon/core/theme/app_colors.dart';
import 'package:yeogicon/core/ui.dart';
import 'package:yeogicon/features/gifticon/data/models/gifticon.dart';
import 'package:yeogicon/features/gifticon/presentation/widgets/brand_icons.dart';

/// 기프티콘 종류 색으로 채운 둥근 사각형에 흰 아이콘. 아이콘은 가로·세로 가운데
///
/// [shop]을 주면 브랜드에 맞는 세부 메뉴 아이콘(BBQ → 닭다리), 없거나 모르는 브랜드면 종류 아이콘
class ShopLogo extends StatelessWidget {
  const ShopLogo({super.key, required this.category, this.shop, this.size = 44});

  final GifticonCategory category;
  final String? shop;
  final double size;

  /// 종류 색. 바코드 화면 바탕에도 쓴다
  static Color colorOf(GifticonCategory category) => switch (category) {
    GifticonCategory.cafe => AppColors.cafe,
    GifticonCategory.dessert => AppColors.dessert,
    GifticonCategory.food => AppColors.food,
    GifticonCategory.store => AppColors.store,
    GifticonCategory.other => AppColors.other,
  };

  /// 아이콘. 지도 핀·필터에도 쓴다
  static IconData iconOf(GifticonCategory category, {String? shop}) =>
      shop == null ? BrandIcons.ofCategory(category) : BrandIcons.of(shop, category);

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(color: colorOf(category), borderRadius: BorderRadius.circular(size * 0.28)),
    child: Icon(
      iconOf(category, shop: shop),
      size: size * 0.5,
      color: AppColors.paper,
    ),
  );
}
