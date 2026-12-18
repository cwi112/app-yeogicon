import 'package:flutter_naver_map/flutter_naver_map.dart';
import 'package:yeogicon/core/theme/app_colors.dart';
import 'package:yeogicon/core/ui.dart';
import 'package:yeogicon/features/gifticon/data/models/gifticon.dart';
import 'package:yeogicon/features/gifticon/presentation/widgets/shop_logo.dart';

/// 지도 위 매장 핀. 기프티콘 종류 색 동그라미에 흰 아이콘, 아래로 뾰족한 꼬리 (시안 v7)
///
/// 종류 색·브랜드 아이콘 조합마다 그림은 한 번만 만들어 둔다.
class PlacePins {
  final _cache = <(GifticonCategory, IconData), NOverlayImage>{};

  static const size = Size(36, 44);

  /// 핀의 뾰족한 끝이 매장 위치에 오게
  static const anchor = NPoint(0.5, 1);

  Future<NOverlayImage> icon(BuildContext context, GifticonCategory category, String shop) async {
    final glyph = ShopLogo.iconOf(category, shop: shop);
    return _cache[(category, glyph)] ??= await NOverlayImage.fromWidget(
      widget: _Pin(category, glyph),
      size: size,
      context: context,
    );
  }
}

class _Pin extends StatelessWidget {
  const _Pin(this.category, this.glyph);

  final GifticonCategory category;
  final IconData glyph;

  @override
  Widget build(BuildContext context) {
    final color = ShopLogo.colorOf(category);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.paper, width: 3),
            boxShadow: const [BoxShadow(color: Color(0x3317202E), blurRadius: 4, offset: Offset(0, 2))],
          ),
          child: Icon(glyph, size: 17, color: AppColors.paper),
        ),
        CustomPaint(size: const Size(12, 8), painter: _TailPainter(color)),
      ],
    );
  }
}

class _TailPainter extends CustomPainter {
  _TailPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _TailPainter oldDelegate) => oldDelegate.color != color;
}
