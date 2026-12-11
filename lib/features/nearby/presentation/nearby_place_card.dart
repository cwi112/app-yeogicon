import 'package:getx_starter_kit/getx_starter_kit.dart';
import 'package:yeogicon/core/theme/app_colors.dart';
import 'package:yeogicon/core/theme/app_shadows.dart';
import 'package:yeogicon/core/theme/app_text_styles.dart';
import 'package:yeogicon/core/ui.dart';
import 'package:yeogicon/features/gifticon/data/models/gifticon.dart';
import 'package:yeogicon/features/gifticon/presentation/widgets/dday_pill.dart';
import 'package:yeogicon/features/gifticon/presentation/widgets/shop_logo.dart';
import 'package:yeogicon/features/nearby/data/kakao_place_api.dart';

/// 핀을 누르면 아래에 뜨는 매장 카드. 이 매장에서 쓸 수 있는 기프티콘을 보여 준다.
class NearbyPlaceCard extends StatelessWidget {
  const NearbyPlaceCard({
    super.key,
    required this.place,
    required this.category,
    required this.gifticons,
    required this.distance,
    required this.onOpen,
    required this.onClose,
  });

  final NearbyPlace place;
  final GifticonCategory category;
  final List<Gifticon> gifticons;
  final String? distance;
  final ValueChanged<Gifticon> onOpen;
  final VoidCallback onClose;

  /// 기프티콘이 많아도 지도를 다 가리지 않게
  static const _maxListHeight = 200.0;

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final meta = [?distance, place.address].join(' · ');
    return DecoratedBox(
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(24), boxShadow: AppShadows.floating),
      child: Material(
        color: AppColors.paper,
        borderRadius: BorderRadius.circular(24),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 8, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ShopLogo(category: category, size: 40),
                  const Width(12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(place.name, style: AppTextStyles.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                        const Height(2),
                        Text(meta, style: AppTextStyles.caption, maxLines: 1, overflow: TextOverflow.ellipsis),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: onClose,
                    tooltip: '닫기',
                    icon: const Icon(Icons.close_rounded, color: AppColors.muted),
                  ),
                ],
              ),
              const Height(10),
              Padding(
                padding: const EdgeInsets.only(right: 10),
                child: Text('여기서 쓸 수 있어요 ${gifticons.length}개', style: AppTextStyles.groupTitle),
              ),
              const Height(6),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: _maxListHeight),
                child: ListView(
                  shrinkWrap: true,
                  padding: const EdgeInsets.only(right: 10),
                  children: [
                    for (final g in gifticons)
                      InkWell(
                        onTap: () => onOpen(g),
                        borderRadius: BorderRadius.circular(14),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  g.name,
                                  style: AppTextStyles.itemTitle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const Width(8),
                              DdayPill(gifticon: g, today: today),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const Height(4),
              // 카카오 로컬 API 이용 시 출처 표시 권장
              Text('장소 검색: 카카오맵', style: AppTextStyles.tiny.copyWith(color: AppColors.placeholder)),
            ],
          ),
        ),
      ),
    );
  }
}
