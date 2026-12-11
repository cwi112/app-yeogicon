import 'package:yeogicon/core/theme/app_colors.dart';
import 'package:yeogicon/core/ui.dart';
import 'package:yeogicon/features/gifticon/data/models/gifticon.dart';

/// 기프티콘 종류 색으로 채운 둥근 사각형에 흰 아이콘. 아이콘은 가로·세로 가운데
class ShopLogo extends StatelessWidget {
  const ShopLogo({super.key, required this.category, this.size = 44});

  final GifticonCategory category;
  final double size;

  /// 종류 색. 바코드 화면 바탕에도 쓴다
  static Color colorOf(GifticonCategory category) => _style(category).$2;

  /// 종류 아이콘. 지도 핀에도 쓴다
  static IconData iconOf(GifticonCategory category) => _style(category).$1;

  static (IconData, Color) _style(GifticonCategory category) => switch (category) {
    GifticonCategory.cafe => (Icons.coffee_rounded, AppColors.cafe),
    GifticonCategory.dessert => (Icons.icecream_rounded, AppColors.dessert),
    GifticonCategory.food => (Icons.lunch_dining_rounded, AppColors.food),
    GifticonCategory.store => (Icons.storefront_rounded, AppColors.store),
    GifticonCategory.other => (Icons.card_giftcard_rounded, AppColors.other),
  };

  @override
  Widget build(BuildContext context) {
    final (icon, background) = _style(category);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(size * 0.28)),
      child: Icon(icon, size: size * 0.5, color: AppColors.paper),
    );
  }
}
