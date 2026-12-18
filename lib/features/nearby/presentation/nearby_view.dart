import 'dart:async';
import 'dart:ui' show ImageFilter;

import 'package:flutter_naver_map/flutter_naver_map.dart';
import 'package:get/get.dart';
import 'package:getx_starter_kit/getx_starter_kit.dart';
import 'package:yeogicon/core/theme/app_colors.dart';
import 'package:yeogicon/core/theme/app_shadows.dart';
import 'package:yeogicon/core/theme/app_text_styles.dart';
import 'package:yeogicon/core/ui.dart';
import 'package:yeogicon/features/nearby/presentation/my_location_marker.dart';
import 'package:yeogicon/features/nearby/presentation/nearby_place_card.dart';
import 'package:yeogicon/features/nearby/presentation/nearby_sheet.dart';
import 'package:yeogicon/features/nearby/presentation/nearby_view_model.dart';
import 'package:yeogicon/features/nearby/presentation/place_pin.dart';
import 'package:yeogicon/shared/widgets/app_bottom_nav.dart';
import 'package:yeogicon/shared/widgets/empty_view.dart';

/// 주변 매장 탭. 네이버 지도에 내 위치와, 가진 기프티콘을 쓸 수 있는 주변 매장 핀을 보여 준다.
class NearbyView extends BaseView<NearbyViewModel> {
  const NearbyView({super.key});

  @override
  PreferredSizeWidget? appBar(BuildContext context) => null;

  @override
  Color? pageColor(BuildContext context) => AppColors.canvas;

  /// 지도는 상태 표시줄 뒤까지 꽉 채운다.
  @override
  bool get useSafeArea => false;

  @override
  Widget body(BuildContext context) {
    if (!controller.mapAvailable) {
      return const SafeArea(
        child: EmptyView(
          icon: Icons.place_outlined,
          title: '지도를 불러올 수 없어요',
          description: '네이버 지도 키(NAVER_MAP_CLIENT_ID)가 .env에 있는지 확인해 주세요',
        ),
      );
    }
    // 탭을 처음 열 때 지도를 만든다 (앱을 켜자마자 위치 권한을 묻지 않게)
    return Obx(() => controller.opened.value ? _NearbyMap(controller) : const SizedBox.expand());
  }
}

class _NearbyMap extends StatefulWidget {
  const _NearbyMap(this.vm);

  final NearbyViewModel vm;

  @override
  State<_NearbyMap> createState() => _NearbyMapState();
}

class _NearbyMapState extends State<_NearbyMap> {
  final _pins = PlacePins();
  NaverMapController? _map;
  Worker? _placesWorker;
  Worker? _researchWorker;

  /// "이 위치에서 매장 검색"을 누르면 찾을 반경을 보여 주는 연한 원.
  /// 검색 버튼이 뜬 상태로 지도가 1초 넘게 멈추면, 지도 가운데를 기준으로 3초 동안 보인다
  late final _area = NCircleOverlay(
    id: 'search-area',
    center: NearbyViewModel.fallbackCenter,
    radius: NearbyViewModel.searchRadius.toDouble(),
    color: Colors.transparent,
    outlineColor: Colors.transparent,
    outlineWidth: 1.5,
  );
  Timer? _areaTimer;
  Timer? _areaFade;

  static const _areaWaitBefore = Duration(seconds: 1);
  static const _areaShowFor = Duration(seconds: 3);

  NearbyViewModel get vm => widget.vm;

  Future<void> _onMapReady(NaverMapController map) async {
    _map = map;
    final marker = await MyLocationMarker.create(context);
    if (!mounted) return;
    map.setMyLocationTracker(YeogiconLocationTracker(marker: marker, onLocated: vm.onLocated));
    _placesWorker = ever(vm.visible, (_) => _drawPins());
    // 검색 버튼이 사라지면(눌러서 찾기 시작 등) 원도 같이 감춘다
    _researchWorker = ever(vm.canResearch, (can) {
      if (can) return;
      _areaTimer?.cancel();
      _fadeArea(to: 0);
    });
    await map.addOverlay(_area);
    vm.attach(map);
    _onCameraIdle();
  }

  Future<void> _onCameraIdle() async {
    final map = _map;
    if (map == null) return;
    final camera = await map.getCameraPosition();
    vm.onCameraIdle(camera.target);
    // 검색 버튼을 눌러 지도를 맞춘 뒤면, 찾는 반경을 바로 보여 준다
    final searched = vm.takeJustSearched();
    if (searched != null) {
      _areaTimer?.cancel();
      return _showArea(searched);
    }
    // 검색 버튼이 뜬 채로 1초 넘게 멈춰 있으면 찾을 반경을 보여 준다
    _areaTimer?.cancel();
    _areaTimer = Timer(_areaWaitBefore, _showArea);
  }

  /// 지도가 다시 움직이면 원을 바로 감춘다
  void _onCameraChange(NCameraUpdateReason reason, bool animated) {
    _areaTimer?.cancel();
    _fadeArea(to: 0);
  }

  void _showArea([NLatLng? at]) {
    final center = at ?? vm.searchArea;
    if (!mounted || center == null) return;
    _area.setCenter(center);
    _fadeArea(to: 1);
    _areaTimer = Timer(_areaShowFor, () => _fadeArea(to: 0));
  }

  double _areaOpacity = 0;

  /// 원을 부드럽게 나타내거나 감춘다 (지도 위 그림이라 색의 투명도를 조금씩 바꾼다)
  void _fadeArea({required double to}) {
    _areaFade?.cancel();
    if (_areaOpacity == to) return;
    const steps = 8;
    final from = _areaOpacity;
    var i = 0;
    _areaFade = Timer.periodic(const Duration(milliseconds: 30), (t) {
      i++;
      _areaOpacity = from + (to - from) * (i / steps);
      _area.setColor(AppColors.brand.withValues(alpha: 0.10 * _areaOpacity));
      _area.setOutlineColor(AppColors.brand.withValues(alpha: 0.45 * _areaOpacity));
      if (i >= steps) t.cancel();
    });
  }

  /// 매장 목록이 바뀌면 핀을 모두 지우고 다시 찍는다
  Future<void> _drawPins() async {
    final map = _map;
    if (map == null) return;
    final markers = <NMarker>{};
    for (final place in vm.visible) {
      final icon = await _pins.icon(context, vm.categoryOf(place.shop));
      if (!mounted) return;
      final marker = NMarker(
        id: place.id,
        position: NLatLng(place.lat, place.lng),
        icon: icon,
        size: PlacePins.size,
        anchor: PlacePins.anchor,
        // 매장 이름은 많이 확대했을 때만 (평소엔 핀을 눌러 카드로 본다)
        caption: NOverlayCaption(text: place.name, textSize: 11, color: AppColors.ink2, minZoom: 17),
      )..setOnTapListener((_) => vm.focus(place));
      markers.add(marker);
    }
    await map.clearOverlays(type: NOverlayType.marker);
    if (markers.isNotEmpty) await map.addOverlayAll(markers);
  }

  /// 아래 목록 시트
  final _sheet = DraggableScrollableController();
  NearbySheetSizes? _sizes;

  /// 지금 시트 높이(px). 끄는 동안 매 순간 바뀐다 → 지도·버튼 위치
  final _sheetPx = ValueNotifier<double?>(null);

  /// 시트가 마지막으로 멈춘 높이(px). 지도 안쪽 여백은 이 값으로만 바꾼다 (끄는 동안 바꾸면 지도가 버벅인다)
  double? _settledPx;
  Timer? _settleTimer;
  Worker? _selectedWorker;

  @override
  void initState() {
    super.initState();
    _sheet.addListener(_onSheetMoved);
    // 매장을 고르면 시트를 접어 떠 있는 카드가 보이게 한다 (3차에서 카드를 시트 안으로 옮긴다)
    _selectedWorker = ever(vm.selected, (place) {
      final sizes = _sizes;
      if (place == null || sizes == null || !_sheet.isAttached) return;
      _sheet.animateTo(
        sizes.fraction(sizes.collapsed),
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
      );
    });
  }

  void _onSheetMoved() {
    final sizes = _sizes;
    if (sizes == null || !_sheet.isAttached) return;
    final px = _sheet.pixels;
    _sheetPx.value = px;
    // 중간과 펼침의 가운데를 넘으면 하단 메뉴를 숨긴다
    vm.onSheetExpanded(px > (sizes.middle + sizes.expanded) / 2);
    // 잠깐(0.15초) 더 안 움직이면 멈춘 것으로 보고 지도 안쪽 여백을 맞춘다
    _settleTimer?.cancel();
    _settleTimer = Timer(const Duration(milliseconds: 150), () => _settle(sizes));
  }

  /// 시트가 멈추면: 끄는 동안 밀어 둔 만큼 지도 카메라를 실제로 옮기고, 밀어 둔 것은 0으로 되돌린다.
  ///
  /// 네이버 지도는 안쪽 여백을 바꿔도 화면 속 지도를 그대로 두고 가운데 좌표만 바꾼다.
  /// 그래서 여백만 바꾸면 끄는 동안 밀린 지도가 놓는 순간 제자리로 튀어 돌아간다.
  ///
  /// 카메라를 옮기는 동안 시트가 또 멈추면(놓는 순간 살짝 출렁일 때) 두 번이 엇갈려 지도가 어긋난다.
  /// 그래서 한 번에 하나씩만 하고, 끝난 뒤 시트가 그새 다른 높이에 있으면 한 번 더 맞춘다.
  Future<void> _settle(NearbySheetSizes sizes) async {
    if (_settling) return;
    _settling = true;
    try {
      await _settleOnce(sizes);
    } finally {
      _settling = false;
    }
    if (mounted && _sheet.isAttached && (_mapEdge(sizes, _sheet.pixels) - (_settledPx ?? 0)).abs() > 1) {
      _settleTimer?.cancel();
      _settleTimer = Timer(const Duration(milliseconds: 150), () => _settle(sizes));
    }
  }

  bool _settling = false;

  Future<void> _settleOnce(NearbySheetSizes sizes) async {
    final map = _map;
    final old = _settledPx;
    if (!mounted || old == null || !_sheet.isAttached) return;
    final settled = _mapEdge(sizes, _sheet.pixels);
    if ((settled - old).abs() <= 1) return;
    final shift = -(settled - old) / 2;
    if (map != null) {
      // 지금 여백의 가운데(지도 자체 좌표)에 와야 할 곳 = 지금 그 자리에서 밀린 만큼 떨어진 곳
      final insets = MediaQuery.paddingOf(context);
      final overscan = _overscanOf(sizes);
      final centerY = overscan + (insets.top + sizes.screen - old) / 2;
      final width = MediaQuery.sizeOf(context).width;
      final target = await map.screenLocationToLatLng(NPoint(width / 2, centerY - shift));
      await map.updateCamera(NCameraUpdate.scrollAndZoomTo(target: target));
    }
    if (mounted) setState(() => _settledPx = settled);
  }

  static double _overscanOf(NearbySheetSizes s) => (s.middle - s.collapsed) / 2 + 8;

  /// 카메라·안쪽 여백을 맞추는 시트 높이: 접힘~중간까지만.
  /// 중간보다 위는 지도를 밀어 두기만 하고 카메라는 그대로 둔다 → 다시 내리면 보던 자리로 정확히 돌아온다
  static double _mapEdge(NearbySheetSizes s, double px) => px.clamp(s.collapsed, s.middle);

  /// 끄는 동안 지도를 미는 양: 시트가 움직인 만큼의 절반(펼침까지) → 보던 곳이 남은 지도 가운데에 머문다.
  /// 위로 밀 때 드러나는 지도 아래쪽은 시트가 덮고 있어 크게 깔아 둘 필요가 없다
  static double _mapShift(NearbySheetSizes s, double px, double settled) =>
      -(px.clamp(s.collapsed, s.expanded) - settled) / 2;

  void _showMap() {
    final sizes = _sizes;
    if (sizes == null || !_sheet.isAttached) return;
    _sheet.animateTo(
      sizes.fraction(sizes.middle),
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
  }

  NearbySheetSizes _sizesOf(double screen, EdgeInsets insets) {
    // 하단 메뉴 윗변 (아래에서 잰 높이)
    final navTop = insets.bottom + AppBottomNav.contentInset - 12;
    final collapsed = navTop + 92;
    final expanded = screen - (insets.top + 60);
    final middle = (screen * 0.45).clamp(collapsed + 120, expanded - 80).toDouble();
    return NearbySheetSizes(screen: screen, collapsed: collapsed, middle: middle, expanded: expanded);
  }

  @override
  void dispose() {
    _areaTimer?.cancel();
    _areaFade?.cancel();
    _settleTimer?.cancel();
    _placesWorker?.dispose();
    _researchWorker?.dispose();
    _selectedWorker?.dispose();
    _sheet.removeListener(_onSheetMoved);
    _sheet.dispose();
    _sheetPx.dispose();
    vm.onSheetExpanded(false);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final insets = MediaQuery.paddingOf(context);
    return LayoutBuilder(
      builder: (context, box) {
        final sizes = _sizes = _sizesOf(box.maxHeight, insets);
        final settled = _settledPx ??= sizes.middle;
        // 지도는 위아래로 이만큼 화면 밖까지 크게 둔다. 시트를 따라 지도를 밀어도 빈 곳이 드러나지 않게
        final overscan = _overscanOf(sizes);
        return Stack(
          children: [
            ValueListenableBuilder<double?>(
              valueListenable: _sheetPx,
              // 시트가 움직인 만큼의 절반을 지도도 같이 민다 → 보던 곳이 보이는 영역 가운데에 머문다
              builder: (_, px, map) => Positioned(
                left: 0,
                right: 0,
                top: -overscan,
                bottom: -overscan,
                child: Transform.translate(
                  offset: Offset(0, px == null ? 0 : _mapShift(sizes, px, settled)),
                  child: map,
                ),
              ),
              child: NaverMap(
                options: NaverMapViewOptions(
                  initialCameraPosition: const NCameraPosition(target: NearbyViewModel.fallbackCenter, zoom: 15),
                  locale: const Locale('ko'),
                  // 보이는 영역 = 상태 표시줄 아래 ~ 시트 위. 네이버 로고·축척도 시트 바로 위에 온다
                  contentPadding: EdgeInsets.only(top: overscan + insets.top, bottom: overscan + settled),
                  logoAlign: NLogoAlign.leftBottom,
                  tiltGesturesEnable: false,
                ),
                onMapReady: _onMapReady,
                onCameraIdle: _onCameraIdle,
                onCameraChange: _onCameraChange,
                onMapTapped: (_, _) => vm.select(null),
              ),
            ),
            NearbySheet(
              vm: vm,
              controller: _sheet,
              sizes: sizes,
              bottomInset: insets.bottom + AppBottomNav.contentInset,
            ),
            ValueListenableBuilder<double?>(
              valueListenable: _sheetPx,
              builder: (_, px, child) {
                final top = px ?? sizes.middle;
                return Positioned(
                  left: 16,
                  right: 16,
                  bottom: top + 12,
                  // 펼침 쪽으로 올라가면 내 위치 버튼·카드는 흐려지며 사라진다
                  child: IgnorePointer(
                    ignoring: top > sizes.middle + 40,
                    child: Opacity(opacity: (1 - (top - sizes.middle) / 80).clamp(0.0, 1.0), child: child),
                  ),
                );
              },
              child: _floating(),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: insets.bottom + 20,
              child: Obx(() {
                final show = vm.sheetExpanded;
                return IgnorePointer(
                  ignoring: !show,
                  child: AnimatedOpacity(
                    opacity: show ? 1 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: Center(child: _MapButton(onPressed: _showMap)),
                  ),
                );
              }),
            ),
            _top(insets),
          ],
        );
      },
    );
  }

  /// 시트 위에 붙어 다니는 것: 내 위치 버튼 + 고른 매장 카드
  Widget _floating() => AnimatedSize(
    duration: _cardDuration,
    curve: Curves.easeOutCubic,
    alignment: Alignment.bottomCenter,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        _GlassCircleButton(icon: Icons.my_location_rounded, tooltip: '내 위치로', onPressed: vm.fixAccess),
        Obx(() {
          final place = vm.selected.value;
          return AnimatedSwitcher(
            duration: _cardDuration,
            reverseDuration: const Duration(milliseconds: 160),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            // 아래에서 살짝 올라오며 나타난다
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween(begin: const Offset(0, 0.12), end: Offset.zero).animate(animation),
                child: child,
              ),
            ),
            layoutBuilder: (current, previous) =>
                Stack(alignment: Alignment.bottomCenter, children: [...previous, ?current]),
            child: place == null
                ? const SizedBox(key: ValueKey('none'), width: double.infinity)
                : Padding(
                    key: ValueKey(place.id),
                    padding: const EdgeInsets.only(top: 12),
                    child: NearbyPlaceCard(
                      place: place,
                      category: vm.categoryOf(place.shop),
                      gifticons: vm.usableAt(place),
                      distance: vm.distanceText(place),
                      onOpen: vm.openGifticon,
                      onClose: () => vm.select(null),
                    ),
                  ),
          );
        }),
      ],
    ),
  );

  /// 위쪽: 브랜드 필터 + 검색 버튼·안내
  Widget _top(EdgeInsets insets) => Positioned(
    left: 0,
    right: 0,
    top: insets.top + 10,
    child: Column(
      children: [
        Obx(() => _ShopFilter(shops: vm.shops, selected: vm.filter.value, onSelect: vm.setFilter)),
        const Height(10),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Obx(() {
            final access = vm.access.value;
            if (access.blocked) return _AccessBanner(access, onFix: vm.fixAccess);
            final Widget top;
            if (vm.canResearch.value && !vm.searching.value) {
              top = _ResearchButton(onPressed: vm.onResearchPressed);
            } else {
              final status = _statusTextOf(vm);
              top = status == null ? const SizedBox.shrink() : _StatusChip(status);
            }
            return AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: ScaleTransition(scale: Tween(begin: 0.92, end: 1.0).animate(animation), child: child),
              ),
              child: KeyedSubtree(
                key: ValueKey(top.runtimeType),
                child: Center(child: top),
              ),
            );
          }),
        ),
      ],
    ),
  );
}

/// 목록을 펼쳤을 때 아래에 뜨는 "지도 보기" 버튼. 누르면 시트가 중간으로 내려간다
class _MapButton extends StatelessWidget {
  const _MapButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      borderRadius: BorderRadius.all(Radius.circular(999)),
      boxShadow: AppShadows.floating,
    ),
    child: Material(
      color: AppColors.primary,
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 16, 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.map_outlined, size: 18, color: AppColors.paper),
              const Width(6),
              Text(
                '지도 보기',
                style: AppTextStyles.label.copyWith(color: AppColors.paper, fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

const _cardDuration = Duration(milliseconds: 260);

/// 위쪽 작은 상태 안내. 검색 중이거나 근처에 매장이 없을 때만
String? _statusTextOf(NearbyViewModel vm) {
  if (vm.searching.value) return '주변 매장을 찾고 있어요';
  if (vm.searchedOnce.value && vm.visible.isEmpty) {
    final shop = vm.filter.value;
    return shop == null ? '근처 1km 안에 쓸 수 있는 매장이 없어요' : '근처 1km 안에 $shop 매장이 없어요';
  }
  return null;
}

/// 지도를 멀리 옮겼을 때 위에 뜨는 검색 버튼. 지도를 움직일 때마다 찾지 않아 카카오 호출을 아낀다.
class _ResearchButton extends StatelessWidget {
  const _ResearchButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      borderRadius: BorderRadius.all(Radius.circular(999)),
      boxShadow: AppShadows.floating,
    ),
    child: Material(
      color: AppColors.paper,
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 9, 16, 9),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.refresh_rounded, size: 18, color: AppColors.brand),
              const Width(6),
              Text(
                '이 위치에서 매장 검색',
                style: AppTextStyles.label.copyWith(color: AppColors.primary, fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// 위쪽 브랜드 필터: 전체 + 가진 기프티콘의 교환처. 옆으로 밀어서 넘긴다.
class _ShopFilter extends StatefulWidget {
  const _ShopFilter({required this.shops, required this.selected, required this.onSelect});

  final List<String> shops;
  final String? selected;
  final ValueChanged<String?> onSelect;

  @override
  State<_ShopFilter> createState() => _ShopFilterState();
}

class _ShopFilterState extends State<_ShopFilter> {
  /// 고른 칩. 바코드 화면에서 브랜드를 골라 왔을 때 그 칩이 화면 밖이면 보이게 민다
  final _selectedKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _revealSelected();
  }

  @override
  void didUpdateWidget(_ShopFilter old) {
    super.didUpdateWidget(old);
    if (old.selected != widget.selected) _revealSelected();
  }

  void _revealSelected() => WidgetsBinding.instance.addPostFrameCallback((_) {
    final chip = _selectedKey.currentContext;
    if (chip != null && chip.mounted) {
      Scrollable.ensureVisible(
        chip,
        alignment: 0.5,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
      );
    }
  });

  @override
  Widget build(BuildContext context) {
    final shops = widget.shops;
    final selected = widget.selected;
    final onSelect = widget.onSelect;
    if (shops.isEmpty) return const SizedBox.shrink();
    final items = <(String, String?)>[('전체', null), for (final s in shops) (s, s)];
    return SizedBox(
      height: 40,
      child: ListView.separated(
        // 칩이 몇 개 안 돼서 모두 만들어 두고, 고른 칩으로 밀 수 있게 한다
        scrollCacheExtent: const ScrollCacheExtent.pixels(2000),
        scrollDirection: Axis.horizontal,
        // 그림자가 잘리지 않게 위아래 여유
        padding: const EdgeInsets.symmetric(horizontal: 16),
        clipBehavior: Clip.none,
        itemCount: items.length,
        separatorBuilder: (_, _) => const Width(8),
        itemBuilder: (_, i) {
          final (label, value) = items[i];
          final on = value == selected;
          return Semantics(
            key: on ? _selectedKey : null,
            selected: on,
            button: true,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              decoration: BoxDecoration(
                color: on ? AppColors.primary : AppColors.paper,
                borderRadius: BorderRadius.circular(999),
                boxShadow: AppShadows.floating,
              ),
              child: Material(
                type: MaterialType.transparency,
                shape: const StadiumBorder(),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => onSelect(value),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Center(
                      child: Text(
                        label,
                        style: AppTextStyles.label.copyWith(
                          color: on ? AppColors.paper : AppColors.ink2,
                          fontWeight: on ? FontWeight.w700 : FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
    decoration: BoxDecoration(
      color: AppColors.paper,
      borderRadius: BorderRadius.circular(999),
      boxShadow: AppShadows.floating,
    ),
    child: Text(
      text,
      style: AppTextStyles.label.copyWith(color: AppColors.ink2, fontWeight: FontWeight.w600),
    ),
  );
}

/// 위치 권한이 없을 때 위에 뜨는 안내
class _AccessBanner extends StatelessWidget {
  const _AccessBanner(this.access, {required this.onFix});

  final LocationAccess access;
  final VoidCallback onFix;

  @override
  Widget build(BuildContext context) {
    // 거부 방식마다 고치는 곳이 다르다: 권한 창을 다시 띄움 / 앱 설정 / 휴대폰 위치 설정
    final (String text, String action) = switch (access) {
      LocationAccess.deniedForever => ('설정 > 여기콘 > 위치를 켜면\n가까운 매장을 보여 드려요', '설정 열기'),
      LocationAccess.serviceOff => ('휴대폰 위치가 꺼져 있어요\n켜면 가까운 매장을 보여 드려요', '위치 켜기'),
      _ => ('위치 권한을 켜면\n가까운 매장을 보여 드려요', '권한 켜기'),
    };
    // 지도 위라 그림자로 떠 보이게
    return DecoratedBox(
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(18), boxShadow: AppShadows.floating),
      child: Material(
        color: AppColors.paper,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
          child: Row(
            children: [
              const Icon(Icons.location_off_outlined, size: 22, color: AppColors.muted),
              const Width(10),
              Expanded(
                child: Text(text, style: AppTextStyles.label.copyWith(color: AppColors.ink2, height: 1.4)),
              ),
              TextButton(
                onPressed: onFix,
                child: Text(
                  action,
                  style: AppTextStyles.label.copyWith(color: AppColors.brand, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 하단 메뉴와 같은 유리 느낌의 동그란 버튼
class _GlassCircleButton extends StatelessWidget {
  const _GlassCircleButton({required this.icon, required this.tooltip, required this.onPressed});

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  static const _size = 48.0;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: tooltip,
    child: DecoratedBox(
      decoration: const BoxDecoration(shape: BoxShape.circle, boxShadow: AppShadows.floating),
      child: ClipOval(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Material(
            color: AppColors.paper.withValues(alpha: 0.8),
            child: InkWell(
              onTap: onPressed,
              child: SizedBox(
                width: _size,
                height: _size,
                child: Icon(icon, size: 24, color: AppColors.primary),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
