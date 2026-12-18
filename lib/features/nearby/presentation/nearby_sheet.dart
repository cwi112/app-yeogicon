import 'package:get/get.dart';
import 'package:getx_starter_kit/getx_starter_kit.dart';
import 'package:yeogicon/core/theme/app_colors.dart';
import 'package:yeogicon/core/theme/app_text_styles.dart';
import 'package:yeogicon/core/ui.dart';
import 'package:yeogicon/features/gifticon/presentation/widgets/dday_pill.dart';
import 'package:yeogicon/features/gifticon/presentation/widgets/shop_logo.dart';
import 'package:yeogicon/features/nearby/data/kakao_place_api.dart';
import 'package:yeogicon/features/nearby/presentation/nearby_view_model.dart';

/// 주변 매장 지도 아래의 시트 높이 세 단계 (화면 위에서 잰 px가 아니라, 아래에서 잰 시트 높이)
class NearbySheetSizes {
  const NearbySheetSizes({required this.screen, required this.collapsed, required this.middle, required this.expanded});

  /// 화면(지도 영역) 높이
  final double screen;

  /// 접힘: 하단 메뉴 위로 머리·요약 한 줄만
  final double collapsed;

  /// 중간: 처음 모양. 지도 위쪽 절반 + 목록 서너 줄
  final double middle;

  /// 펼침: 위쪽 브랜드 필터 바로 아래까지
  final double expanded;

  double fraction(double px) => px / screen;
}

/// 지금 찾은 매장 목록 시트. 끌어서 접힘·중간·펼침 세 높이에 멈춘다.
///
/// 시트 높이에 따라 지도·버튼을 옮기는 일은 [controller]를 듣는 쪽(주변 매장 화면)이 한다.
class NearbySheet extends StatelessWidget {
  const NearbySheet({
    super.key,
    required this.vm,
    required this.controller,
    required this.sizes,
    required this.bottomInset,
  });

  final NearbyViewModel vm;
  final DraggableScrollableController controller;
  final NearbySheetSizes sizes;

  /// 하단 메뉴가 차지하는 높이(화면 아래에서 메뉴 윗변까지). 목록은 이 위에서 끝나고,
  /// 그 아래는 빈 시트 바탕이라 메뉴 뒤로 목록이 비쳐 지나가지 않는다
  final double bottomInset;

  static const _radius = BorderRadius.vertical(top: Radius.circular(22));

  @override
  Widget build(BuildContext context) {
    final s = sizes;
    return DraggableScrollableSheet(
      controller: controller,
      initialChildSize: s.fraction(s.middle),
      minChildSize: s.fraction(s.collapsed),
      maxChildSize: s.fraction(s.expanded),
      snap: true,
      snapSizes: [s.fraction(s.middle)],
      snapAnimationDuration: const Duration(milliseconds: 260),
      builder: (context, scroll) => DecoratedBox(
        decoration: const BoxDecoration(
          borderRadius: _radius,
          boxShadow: [BoxShadow(color: Color(0x2417202E), blurRadius: 24, offset: Offset(0, -6))],
        ),
        child: Material(
          color: AppColors.paper,
          borderRadius: _radius,
          clipBehavior: Clip.antiAlias,
          child: Obx(() {
            final places = vm.sorted;
            // 펼쳐서 하단 메뉴가 숨으면 그 자리까지 목록을 쓴다
            final navSpace = vm.sheetExpanded ? MediaQuery.paddingOf(context).bottom : bottomInset;
            final list = CustomScrollView(
              controller: scroll,
              slivers: [
                // 손잡이만 목록을 올려도 위에 붙어 있고, 내용이 밑으로 지나가면 살짝 그림자가 진다
                PinnedHeaderSliver(
                  child: ListenableBuilder(
                    listenable: scroll,
                    builder: (_, _) =>
                        _Handle(lifted: scroll.hasClients && scroll.positions.length == 1 && scroll.offset > 0),
                  ),
                ),
                // 제목·요약은 목록과 함께 위로 밀려 올라간다
                SliverToBoxAdapter(
                  child: _Header(vm: vm, places: places),
                ),
                SliverList.builder(
                  itemCount: places.length,
                  itemBuilder: (_, i) => _PlaceRow(vm: vm, place: places[i], first: i == 0),
                ),
                if (places.isNotEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                      child: Text('장소 검색: 카카오맵', style: AppTextStyles.tiny.copyWith(color: AppColors.placeholder)),
                    ),
                  ),
                const SliverToBoxAdapter(child: Height(16)),
              ],
            );
            return Column(
              children: [
                Expanded(child: list),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  height: navSpace,
                ),
              ],
            );
          }),
        ),
      ),
    );
  }
}

/// 시트 맨 위 손잡이. 목록을 올려도 위에 붙어 있다
class _Handle extends StatelessWidget {
  const _Handle({required this.lifted});

  /// 내용이 손잡이 밑으로 올라가 있음 → 아래쪽에 옅은 그림자
  final bool lifted;

  @override
  Widget build(BuildContext context) {
    // 손잡이는 "끌 수 있다"는 표시만 하면 된다 → 가늘고 연하게.
    // 목록이 밑으로 지나갈 때는 무거운 그림자 대신 아주 옅은 그림자 + 머리카락 선으로 경계만 보여 준다
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      height: 20,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.paper,
        border: Border(bottom: BorderSide(color: lifted ? AppColors.divider : AppColors.paper)),
        boxShadow: [
          BoxShadow(color: Color(lifted ? 0x0A17202E : 0x0017202E), blurRadius: 6, offset: const Offset(0, 2)),
        ],
      ),
      child: Container(
        width: 32,
        height: 4,
        decoration: BoxDecoration(color: AppColors.line, borderRadius: BorderRadius.circular(2)),
      ),
    );
  }
}

/// "쓸 수 있는 매장 N곳" + 가장 가까운 곳 한 줄. 접힘일 때는 손잡이와 이것만 보인다
class _Header extends StatelessWidget {
  const _Header({required this.vm, required this.places});

  final NearbyViewModel vm;
  final List<NearbyPlace> places;

  @override
  Widget build(BuildContext context) {
    final Widget title;
    final String? sub;
    if (vm.searching.value && places.isEmpty) {
      title = Text('주변 매장을 찾고 있어요', style: AppTextStyles.title);
      sub = null;
    } else if (places.isEmpty) {
      title = Text(vm.searchedOnce.value ? '근처에 쓸 수 있는 매장이 없어요' : '주변 매장', style: AppTextStyles.title);
      sub = vm.searchedOnce.value ? '지도를 옮겨 다른 곳에서 찾아보세요' : null;
    } else {
      title = Text.rich(
        TextSpan(
          text: '쓸 수 있는 매장 ',
          children: [
            TextSpan(
              text: '${places.length}곳',
              style: const TextStyle(color: AppColors.brand),
            ),
          ],
        ),
        style: AppTextStyles.title,
      );
      final near = places.first;
      sub = '가장 가까운 곳: ${near.name} ${vm.distanceLabel(near)}';
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          title,
          if (sub != null) ...[
            const Height(4),
            Text(sub, style: AppTextStyles.caption, maxLines: 1, overflow: TextOverflow.ellipsis),
          ],
        ],
      ),
    );
  }
}

/// 목록 한 줄 (시안 A): 로고 · 이름 · 거리와 주소 · 쓸 수 있는 개수 · 가장 급한 남은 날
class _PlaceRow extends StatelessWidget {
  const _PlaceRow({required this.vm, required this.place, required this.first});

  final NearbyViewModel vm;
  final NearbyPlace place;
  final bool first;

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final gifticons = vm.usableAt(place);
    final distance = vm.distanceLabel(place);
    return Semantics(
      button: true,
      label: '${place.name}, $distance, 기프티콘 ${gifticons.length}개',
      excludeSemantics: true,
      child: InkWell(
        onTap: () => vm.focus(place),
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
          foregroundDecoration: first ? null : const _InsetTopLine(left: 20 + 44 + 14, color: AppColors.divider),
          child: Row(
            children: [
              ShopLogo(category: vm.categoryOf(place.shop), size: 44),
              const Width(14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(place.name, style: AppTextStyles.itemTitle, maxLines: 1, overflow: TextOverflow.ellipsis),
                    const Height(4),
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: distance,
                            style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600),
                          ),
                          TextSpan(text: ' · ${place.address}'),
                        ],
                      ),
                      style: AppTextStyles.caption,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const Width(10),
              if (gifticons.isNotEmpty) ...[
                Text('${gifticons.length}개', style: AppTextStyles.label.copyWith(color: AppColors.ink2)),
                const Width(8),
                DdayPill(gifticon: gifticons.first, today: today),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// 줄 위쪽 구분선을 왼쪽 [left]만큼 띄우고 긋는다 (로고 아래로는 선이 지나가지 않게)
class _InsetTopLine extends Decoration {
  const _InsetTopLine({required this.left, required this.color});

  final double left;
  final Color color;

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) => _InsetTopLinePainter(left, color);
}

class _InsetTopLinePainter extends BoxPainter {
  _InsetTopLinePainter(this.left, this.color);

  final double left;
  final Color color;

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    final width = configuration.size?.width ?? 0;
    canvas.drawLine(
      offset + Offset(left, 0.5),
      offset + Offset(width, 0.5),
      Paint()
        ..color = color
        ..strokeWidth = 1,
    );
  }
}
