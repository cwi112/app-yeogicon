import 'package:get/get.dart';
import 'package:getx_starter_kit/getx_starter_kit.dart';
import 'package:yeogicon/core/theme/app_colors.dart';
import 'package:yeogicon/core/theme/app_text_styles.dart';
import 'package:yeogicon/core/ui.dart';
import 'package:yeogicon/features/gifticon/data/models/gifticon.dart';
import 'package:yeogicon/features/gifticon/presentation/widgets/dday_pill.dart';
import 'package:yeogicon/features/gifticon/presentation/widgets/shop_logo.dart';
import 'package:yeogicon/features/nearby/data/kakao_place_api.dart';
import 'package:yeogicon/features/nearby/presentation/nearby_view_model.dart';
import 'package:yeogicon/shared/widgets/app_button.dart';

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
    this.onScroll,
  });

  final NearbyViewModel vm;
  final DraggableScrollableController controller;
  final NearbySheetSizes sizes;

  /// 목록 맨 아래 여백. 마지막 줄이 떠 있는 하단 메뉴에 가리지 않게.
  /// 메뉴 둘레를 빈 띠로 비워 두면 메뉴 좌우에 흰 여백이 드러나 보여서, 목록은 메뉴 뒤로 그대로 지나간다
  final double bottomInset;

  /// 시트 안 스크롤 컨트롤러를 알려 준다 (매장을 골랐다 돌아올 때 보던 자리로 되돌리기)
  final ValueChanged<ScrollController>? onScroll;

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
      builder: (context, scroll) {
        onScroll?.call(scroll);
        return DecoratedBox(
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
              final picked = vm.selected.value;
              // 여기(Obx 안)서 읽어야 상태가 바뀔 때 빈 목록 안내도 같이 바뀐다
              final empty = vm.emptyReason;
              final shop = vm.filter.value;
              return CustomScrollView(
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
                  // 매장을 고르면 시트 내용이 그 매장 화면으로 바뀐다. 다른 매장으로 바꿀 때는 살짝 흐려지며 교체
                  if (picked != null) ...[
                    SliverToBoxAdapter(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 200),
                        layoutBuilder: (current, previous) =>
                            Stack(alignment: Alignment.topCenter, children: [...previous, ?current]),
                        child: _StoreView(key: ValueKey(picked.id), vm: vm, place: picked),
                      ),
                    ),
                    SliverToBoxAdapter(child: SizedBox(height: bottomInset)),
                  ] else
                    ..._list(places, empty, shop),
                ],
              );
            }),
          ),
        );
      },
    );
  }

  /// 매장 목록 (고른 매장이 없을 때)
  List<Widget> _list(List<NearbyPlace> places, NearbyEmptyReason empty, String? shop) => [
    // 제목·요약은 목록과 함께 위로 밀려 올라간다
    SliverToBoxAdapter(
      child: _Header(vm: vm, places: places, empty: empty, shop: shop),
    ),
    if (places.isEmpty)
      SliverToBoxAdapter(
        child: _EmptyAction(vm: vm, reason: empty),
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
    // 목록은 화면 맨 아래까지 이어지고, 마지막 줄만 떠 있는 하단 메뉴 위로 올라오게 비운다
    SliverToBoxAdapter(child: SizedBox(height: bottomInset)),
  ];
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
  const _Header({required this.vm, required this.places, required this.empty, required this.shop});

  final NearbyViewModel vm;
  final List<NearbyPlace> places;

  /// 목록이 비었을 때 그 이유
  final NearbyEmptyReason empty;

  /// 위쪽 필터에서 고른 브랜드
  final String? shop;

  @override
  Widget build(BuildContext context) {
    final Widget title;
    final String sub;
    if (places.isEmpty) {
      final (text, description) = switch (empty) {
        NearbyEmptyReason.noGifticon => ('아직 등록한 기프티콘이 없어요', '등록하면 쓸 수 있는 근처 매장을 찾아 드려요'),
        NearbyEmptyReason.noUsable => ('지금 쓸 수 있는 기프티콘이 없어요', '새로 등록하면 근처 매장을 찾아 드려요'),
        NearbyEmptyReason.searching => ('주변 매장을 찾고 있어요', '잠시만 기다려 주세요'),
        NearbyEmptyReason.failed => ('주변 매장을 불러오지 못했어요', '인터넷 연결을 확인하고 다시 찾아보세요'),
        NearbyEmptyReason.noPlace => (shop == null ? '근처에 쓸 수 있는 매장이 없어요' : '근처에 $shop 매장이 없어요', '지도를 옮겨 다른 곳에서 찾아보세요'),
      };
      title = Text(text, style: AppTextStyles.title);
      sub = description;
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
          const Height(4),
          Text(sub, style: AppTextStyles.caption, maxLines: 1, overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }
}

/// 매장 목록이 비었을 때 바로 할 수 있는 일. 할 일이 없는 상태(찾는 중 등)면 아무것도 없다
class _EmptyAction extends StatelessWidget {
  const _EmptyAction({required this.vm, required this.reason});

  final NearbyViewModel vm;
  final NearbyEmptyReason reason;

  @override
  Widget build(BuildContext context) {
    final button = switch (reason) {
      NearbyEmptyReason.noGifticon ||
      NearbyEmptyReason.noUsable => AppButton(icon: Icons.add_rounded, label: '기프티콘 등록하기', onPressed: vm.openAdd),
      NearbyEmptyReason.failed => AppButton(label: '다시 찾기', tone: AppButtonTone.secondary, onPressed: vm.searchHere),
      NearbyEmptyReason.searching || NearbyEmptyReason.noPlace => null,
    };
    if (button == null) return const SizedBox.shrink();
    return Padding(padding: const EdgeInsets.fromLTRB(20, 8, 20, 0), child: button);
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
              ShopLogo(category: vm.categoryOf(place.shop), shop: place.shop, size: 44),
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

/// 시트 안 매장 화면 (시안 v8 3번): "목록" · 매장 머리 · 여기서 쓸 수 있는 기프티콘.
///
/// 접힘 높이에서는 손잡이 아래 "목록"과 매장 머리 한 줄까지만 보인다
class _StoreView extends StatelessWidget {
  const _StoreView({super.key, required this.vm, required this.place});

  final NearbyViewModel vm;
  final NearbyPlace place;

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final gifticons = vm.usableAt(place);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 목록으로 돌아가기. 지도 빈 곳·안드로이드 뒤로 가기도 같다
        Padding(
          padding: const EdgeInsets.only(left: 8),
          child: Semantics(
            button: true,
            label: '목록으로 돌아가기',
            excludeSemantics: true,
            child: InkWell(
              onTap: () => vm.select(null),
              borderRadius: BorderRadius.circular(8),
              child: SizedBox(
                height: 24,
                child: Padding(
                  padding: const EdgeInsets.only(left: 6, right: 10),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.chevron_left_rounded, size: 20, color: AppColors.ink2),
                      Text(
                        '목록',
                        style: AppTextStyles.label.copyWith(color: AppColors.ink2, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 10),
          child: Row(
            children: [
              ShopLogo(category: vm.categoryOf(place.shop), shop: place.shop, size: 44),
              const Width(14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(place.name, style: AppTextStyles.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                    const Height(4),
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: vm.distanceLabel(place),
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
              if (gifticons.isNotEmpty) ...[
                const Width(10),
                Text('${gifticons.length}개', style: AppTextStyles.label.copyWith(color: AppColors.ink2)),
                const Width(8),
                DdayPill(gifticon: gifticons.first, today: today),
              ],
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 4),
          child: Text('여기서 쓸 수 있어요 ${gifticons.length}개', style: AppTextStyles.groupTitle),
        ),
        for (final (i, g) in gifticons.indexed)
          _GifticonRow(gifticon: g, today: today, first: i == 0, onTap: vm.openGifticon),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
          // 카카오 로컬 API 이용 시 출처 표시 권장
          child: Text('장소 검색: 카카오맵', style: AppTextStyles.tiny.copyWith(color: AppColors.placeholder)),
        ),
      ],
    );
  }
}

/// 매장 화면의 기프티콘 한 줄: 상품명 · 남은 날 · 화살표. 누르면 바코드 화면
class _GifticonRow extends StatelessWidget {
  const _GifticonRow({required this.gifticon, required this.today, required this.first, required this.onTap});

  final Gifticon gifticon;
  final DateTime today;
  final bool first;
  final ValueChanged<Gifticon> onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () => onTap(gifticon),
    child: Container(
      padding: const EdgeInsets.fromLTRB(20, 14, 12, 14),
      foregroundDecoration: first ? null : const _InsetTopLine(left: 20, color: AppColors.divider),
      child: Row(
        children: [
          Expanded(
            child: Text(gifticon.name, style: AppTextStyles.itemTitle, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
          const Width(8),
          DdayPill(gifticon: gifticon, today: today),
          const Width(4),
          const Icon(Icons.chevron_right_rounded, size: 20, color: AppColors.placeholder),
        ],
      ),
    ),
  );
}
