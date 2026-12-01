import 'package:yeogicon/core/theme/app_colors.dart';
import 'package:yeogicon/core/ui.dart';
import 'package:yeogicon/features/gifticon/data/models/gifticon.dart';

/// 기프티콘 종류 아이콘이 든 둥근 사각형. 아이콘은 가로·세로 가운데
class ShopLogo extends StatelessWidget {
  const ShopLogo({super.key, required this.category, this.size = 44});

  final GifticonCategory category;
  final double size;

  @override
  Widget build(BuildContext context) {
    final (icon, color, background) = switch (category) {
      GifticonCategory.cafe => (Icons.coffee_rounded, AppColors.brand, AppColors.brandSoft),
      GifticonCategory.dessert => (Icons.icecream_rounded, AppColors.pink, AppColors.pinkSoft),
      GifticonCategory.food => (Icons.lunch_dining_rounded, AppColors.orange, AppColors.orangeSoft),
      GifticonCategory.store => (Icons.storefront_rounded, AppColors.blue, AppColors.blueSoft),
      GifticonCategory.other => (Icons.card_giftcard_rounded, AppColors.muted, AppColors.canvas),
    };
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(size * 0.28)),
      child: Icon(icon, size: size * 0.5, color: color),
    );
  }
}
