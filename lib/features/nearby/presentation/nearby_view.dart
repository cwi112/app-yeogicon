import 'dart:async';
import 'dart:ui' show ImageFilter;

import 'package:flutter_naver_map/flutter_naver_map.dart';
import 'package:get/get.dart';
import 'package:getx_starter_kit/getx_starter_kit.dart';
import 'package:yeogicon/core/theme/app_colors.dart';
import 'package:yeogicon/core/theme/app_shadows.dart';
import 'package:yeogicon/core/theme/app_text_styles.dart';
import 'package:yeogicon/core/ui.dart';
import 'package:yeogicon/features/gifticon/data/models/gifticon.dart';
import 'package:yeogicon/features/gifticon/presentation/widgets/shop_logo.dart';
import 'package:yeogicon/features/nearby/data/kakao_place_api.dart';
import 'package:yeogicon/features/nearby/presentation/my_location_marker.dart';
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
    final markers = <String, NMarker>{};
    for (final place in vm.visible) {
      final icon = await _pins.icon(context, vm.categoryOf(place.shop), place.shop);
      if (!mounted) return;
      final marker = NMarker(
        id: place.id,
        position: NLatLng(place.lat, place.lng),
        icon: icon,
        size: PlacePins.size,
        anchor: PlacePins.anchor,
        // 매장 이름은 많이 확대했을 때만 (평소엔 핀을 눌러 시트에서 본다)
        caption: NOverlayCaption(text: place.name, textSize: 11, color: AppColors.ink2, minZoom: 17),
      )..setOnTapListener((_) => vm.focus(place));
      markers[place.id] = marker;
    }
    await map.clearOverlays(type: NOverlayType.marker);
    _markers = markers;
    _emphasize(vm.selected.value);
    if (markers.isNotEmpty) await map.addOverlayAll(markers.values.toSet());
  }

  /// 지금 지도에 찍힌 핀 (매장 id → 핀)
  var _markers = <String, NMarker>{};

  /// 고른 매장 핀은 크게·맨 위로, 나머지는 흐리게. 고른 매장이 없으면 모두 원래대로
  void _emphasize(NearbyPlace? picked) {
    for (final MapEntry(key: id, value: m) in _markers.entries) {
      final on = picked == null || picked.id == id;
      final big = picked != null && picked.id == id;
      m
        ..setAlpha(on ? 1 : 0.45)
        ..setSize(big ? PlacePins.size * 1.25 : PlacePins.size)
        ..setGlobalZIndex(big ? 300000 : 200000);
    }
  }

  /// 아래 목록 시트
  final _sheet = DraggableScrollableController();
  NearbySheetSizes? _sizes;

  /// 지금 시트 높이(px). 끄는 동안 매 순간 바뀐다 → 지도·버튼 위치
  final _sheetPx = ValueNotifier<double?>(null);

  Worker? _selectedWorker;
  Timer? _meTimer;

  /// 시트 안 목록의 스크롤. 매장을 골랐다 돌아올 때 보던 자리로 되돌리려고 기억한다
  ScrollController? _inner;

  /// 매장을 고르기 전 목록 높이(px)와 스크롤 위치
  ({double px, double offset})? _beforePick;

  NearbyPlace? _picked;

  @override
  void initState() {
    super.initState();
    _sheet.addListener(_onSheetMoved);
    _selectedWorker = ever(vm.selected, _onPicked);
  }

  /// 매장을 고르면 시트 내용이 매장 화면으로 바뀌고 높이는 중간으로.
  /// 매장 화면에서 다른 핀을 누르면 높이는 그대로 두고 내용만 바뀐다.
  /// 목록으로 돌아오면 고르기 전 높이와 스크롤 위치로 돌아간다
  void _onPicked(NearbyPlace? place) {
    final before = _picked;
    _picked = place;
    _emphasize(place);
    final sizes = _sizes;
    if (sizes == null || !_sheet.isAttached) return;
    const duration = Duration(milliseconds: 260);
    if (before == null && place != null) {
      final inner = _inner;
      _beforePick = (px: _sheet.pixels, offset: inner != null && inner.hasClients ? inner.offset : 0);
      _jumpInner(0);
      _sheet.animateTo(sizes.fraction(sizes.middle), duration: duration, curve: Curves.easeOutCubic);
    } else if (before != null && place == null) {
      final back = _beforePick;
      _beforePick = null;
      if (back == null) return;
      _jumpInner(back.offset);
      _sheet.animateTo(sizes.fraction(back.px), duration: duration, curve: Curves.easeOutCubic);
    } else if (place != null) {
      _jumpInner(0);
    }
  }

  /// 내용이 바뀐 다음 화면에서 시트 안 스크롤을 옮긴다
  void _jumpInner(double offset) => WidgetsBinding.instance.addPostFrameCallback((_) {
    final inner = _inner;
    if (!mounted || inner == null || !inner.hasClients || inner.positions.length != 1) return;
    inner.jumpTo(offset.clamp(0, inner.position.maxScrollExtent));
  });

  void _onSheetMoved() {
    final sizes = _sizes;
    if (sizes == null || !_sheet.isAttached) return;
    final px = _sheet.pixels;
    _sheetPx.value = px;
    // 중간과 펼침의 가운데를 넘으면 하단 메뉴를 숨긴다
    vm.onSheetExpanded(px > (sizes.middle + sizes.expanded) / 2);
    // 시트가 멈추면(0.2초 더 안 움직이면) 내 위치가 보일 때 그쪽으로 부드럽게 맞춘다
    _meTimer?.cancel();
    _meTimer = Timer(const Duration(milliseconds: 200), () => _centerOnMe(sizes));
  }

  /// 내 위치 점이 지금 보이는 지도 안에 있으면, 시트 높이와 상관없이 점을 보이는 지도 가운데로 부드럽게 옮긴다.
  /// 끄는 동안 민 지도 그림은 그대로 두고 카메라만 애니메이션으로 옮겨서 뚝 끊기지 않는다.
  /// 매장을 골라 둔 때(매장에 맞춰 둔 화면)와 점이 화면 밖일 때(사용자가 다른 곳을 보는 중)는 건드리지 않는다
  Future<void> _centerOnMe(NearbySheetSizes sizes) async {
    final map = _map;
    final me = vm.me.value;
    if (!mounted || map == null || me == null || vm.selected.value != null || !_sheet.isAttached) return;
    final px = _sheet.pixels;
    final insets = MediaQuery.paddingOf(context);
    final width = MediaQuery.sizeOf(context).width;
    // 지도 자체 좌표 → 화면 좌표: 지도는 overscan만큼 위로 크게 깔려 있고, 시트를 따라 _mapShift만큼 밀려 있다
    final p = await map.latLngToScreenLocation(me);
    final y = p.y - _overscanOf(sizes) + _mapShift(sizes, px);
    final top = insets.top;
    final bottom = sizes.screen - px;
    if (!mounted || p.x < 0 || p.x > width || y < top || y > bottom) return;
    // 이미 가운데 근처면 그대로
    if ((y - (top + bottom) / 2).abs() < 12 && (p.x - width / 2).abs() < 12) return;
    await map.updateCamera(
      NCameraUpdate.scrollAndZoomTo(target: me)..setAnimation(duration: const Duration(milliseconds: 350)),
    );
  }

  static double _overscanOf(NearbySheetSizes s) => (s.middle - s.collapsed) / 2 + 8;

  /// 지도를 미는 양: 중간 높이 기준으로 시트가 움직인 만큼의 절반 → 보던 곳이 남은 지도 가운데에 머문다.
  ///
  /// 카메라는 옮기지 않고 지도 그림만 민다. 시트가 멈출 때마다 카메라를 다시 맞추면
  /// 아이폰에서 지도가 뚝뚝 끊기며 초점을 다시 잡는다. 안쪽 여백은 중간 높이로 고정이라
  /// "여백 가운데 + 민 양 = 지금 보이는 지도 가운데"가 어느 높이에서나 맞는다
  /// (매장 고르기·내 위치로 옮기기도 그대로 보이는 지도 가운데에 온다).
  /// 위로 밀 때 드러나는 지도 아래쪽은 시트가 덮고, 아래로 밀 때 위쪽은 overscan이 채운다.
  static double _mapShift(NearbySheetSizes s, double px) => -(px.clamp(s.collapsed, s.expanded) - s.middle) / 2;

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
    // 일반 하단 메뉴(안드로이드 등)는 화면 밖에 있어서 0, 떠 있는 유리 바는 그 윗변
    final navTop = AppBottomNav.floating ? insets.bottom + AppBottomNav.contentInset - 12 : insets.bottom;
    final collapsed = navTop + 104; // 메뉴 위로 시트 머리(손잡이·제목·요약)가 다 보이게
    final expanded = screen - (insets.top + 60);
    final middle = (screen * 0.45).clamp(collapsed + 120, expanded - 80).toDouble();
    return NearbySheetSizes(screen: screen, collapsed: collapsed, middle: middle, expanded: expanded);
  }

  @override
  void dispose() {
    _areaTimer?.cancel();
    _areaFade?.cancel();
    _meTimer?.cancel();
    _placesWorker?.dispose();
    _researchWorker?.dispose();
    _selectedWorker?.dispose();
    _picked = null;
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
        // 매장 화면에서 안드로이드 뒤로 가기 → 목록으로 (주변 매장 탭을 보고 있을 때만)
        return Obx(
          () => PopScope(
            canPop: vm.selected.value == null || !vm.onTab,
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop) vm.select(null);
            },
            child: _stack(sizes, insets),
          ),
        );
      },
    );
  }

  Widget _stack(NearbySheetSizes sizes, EdgeInsets insets) {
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
            child: Transform.translate(offset: Offset(0, px == null ? 0 : _mapShift(sizes, px)), child: map),
          ),
          child: NaverMap(
            options: NaverMapViewOptions(
              initialCameraPosition: const NCameraPosition(target: NearbyViewModel.fallbackCenter, zoom: 15),
              locale: const Locale('ko'),
              // 보이는 영역 = 상태 표시줄 아래 ~ 중간 높이 시트 위 (고정). 다른 높이는 지도를 밀어서 맞춘다
              contentPadding: EdgeInsets.only(top: overscan + insets.top, bottom: overscan + sizes.middle),
              logoAlign: NLogoAlign.leftBottom,
              tiltGesturesEnable: false,
            ),
            onMapReady: _onMapReady,
            onCameraIdle: _onCameraIdle,
            onCameraChange: _onCameraChange,
            onMapTapped: (_, _) => vm.select(null),
          ),
        ),
        // 시트 위에 붙어 다니는 내 위치 버튼. 시트보다 아래 층이라 숨을 때 시트 뒤로 내려간다
        ValueListenableBuilder<double?>(
          valueListenable: _sheetPx,
          builder: (_, px, child) {
            final top = px ?? sizes.middle;
            // 중간보다 조금 더 올리면 시트 뒤로 쏙 내려가 숨고, 다시 내리면 올라온다
            final hidden = top > sizes.middle + 40;
            return Positioned(
              left: 16,
              right: 16,
              bottom: top + 12,
              child: IgnorePointer(
                ignoring: hidden,
                child: AnimatedSlide(
                  offset: hidden ? const Offset(0, 1.6) : Offset.zero,
                  duration: const Duration(milliseconds: 220),
                  curve: hidden ? Curves.easeInCubic : Curves.easeOutCubic,
                  child: child,
                ),
              ),
            );
          },
          child: Align(
            alignment: Alignment.centerRight,
            child: _GlassCircleButton(icon: Icons.my_location_rounded, tooltip: '내 위치로', onPressed: vm.fixAccess),
          ),
        ),
        NearbySheet(
          vm: vm,
          controller: _sheet,
          onScroll: (inner) => _inner = inner,
          sizes: sizes,
          bottomInset: insets.bottom + AppBottomNav.contentInset,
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
  }

  /// 위쪽: 브랜드 필터 + 검색 버튼·안내
  Widget _top(EdgeInsets insets) => Positioned(
    left: 0,
    right: 0,
    top: insets.top + 10,
    child: Column(
      children: [
        Obx(
          () => _ShopFilter(
            shops: vm.shops,
            selected: vm.filter.value,
            onSelect: vm.setFilter,
            categoryOf: vm.categoryOf,
          ),
        ),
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

/// 위쪽 작은 상태 안내. 검색 중이거나 근처에 매장이 없을 때만
String? _statusTextOf(NearbyViewModel vm) {
  if (vm.searching.value) return '주변 매장을 찾고 있어요';
  if (vm.visible.isEmpty && vm.emptyReason == NearbyEmptyReason.noPlace) {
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
  const _ShopFilter({required this.shops, required this.selected, required this.onSelect, required this.categoryOf});

  final List<String> shops;
  final String? selected;
  final ValueChanged<String?> onSelect;

  /// 칩 앞 아이콘: 그 교환처 기프티콘의 종류(카페·디저트·음식·편의점…) 아이콘
  final GifticonCategory Function(String shop) categoryOf;

  /// 작은 칩은 지도 위에서 넓게 번지는 그림자보다 짧고 또렷한 그림자가 잘 보인다
  static const _shadow = [
    BoxShadow(color: Color(0x2917202E), blurRadius: 10, offset: Offset(0, 3)),
    BoxShadow(color: Color(0x1417202E), blurRadius: 2, offset: Offset(0, 1)),
  ];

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
    // 그림자가 잘리지 않게 위아래로 여유를 두고, 그만큼 위로 당겨 칩 자리는 그대로 둔다
    return Transform.translate(
      offset: const Offset(0, -6),
      child: SizedBox(
        height: 40 + 6 + 14,
        child: ListView.separated(
          // 칩이 몇 개 안 돼서 모두 만들어 두고, 고른 칩으로 밀 수 있게 한다
          scrollCacheExtent: const ScrollCacheExtent.pixels(2000),
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 14),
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
                  boxShadow: _ShopFilter._shadow,
                ),
                child: Material(
                  type: MaterialType.transparency,
                  shape: const StadiumBorder(),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => onSelect(value),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(6, 0, 14, 0),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _ChipIcon(shop: value, category: value == null ? null : widget.categoryOf(value), on: on),
                          const Width(6),
                          Text(
                            label,
                            style: AppTextStyles.label.copyWith(
                              color: on ? AppColors.paper : AppColors.ink2,
                              fontWeight: on ? FontWeight.w700 : FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// 필터 칩 앞 동그란 아이콘. 매장 칩은 종류 색에 흰 아이콘, "전체"는 회색 바탕에 모아 보기 아이콘
class _ChipIcon extends StatelessWidget {
  const _ChipIcon({required this.shop, required this.category, required this.on});

  final String? shop;
  final GifticonCategory? category;
  final bool on;

  @override
  Widget build(BuildContext context) {
    final c = category;
    final Color bg;
    final Color fg;
    final IconData icon;
    if (c == null) {
      icon = Icons.apps_rounded;
      bg = on ? AppColors.paper.withValues(alpha: 0.16) : AppColors.canvas;
      fg = on ? AppColors.paper : AppColors.ink2;
    } else {
      icon = ShopLogo.iconOf(c, shop: shop);
      bg = ShopLogo.colorOf(c);
      fg = AppColors.paper;
    }
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
      child: Icon(icon, size: 16, color: fg),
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
