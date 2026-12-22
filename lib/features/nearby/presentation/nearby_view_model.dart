import 'dart:math' as math;

import 'package:flutter_naver_map/flutter_naver_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:getx_starter_kit/getx_starter_kit.dart';
import 'package:yeogicon/app/routes/app_routes.dart';
import 'package:yeogicon/app/shell/shell_view_model.dart';
import 'package:yeogicon/core/config/app_env.dart';
import 'package:yeogicon/core/ui.dart';
import 'package:yeogicon/features/gifticon/data/models/gifticon.dart';
import 'package:yeogicon/features/gifticon/data/repositories/gifticon_repository.dart';
import 'package:yeogicon/features/nearby/data/kakao_place_api.dart';
import 'package:yeogicon/core/theme/app_colors.dart';
import 'package:yeogicon/shared/feedback/app_confirm_sheet.dart';
import 'package:yeogicon/shared/feedback/app_toast.dart';

/// 위치 권한 상태
enum LocationAccess {
  unknown,
  granted,

  /// 아직 안 물었거나, 한 번 거부함(안드로이드는 한 번 더 물을 수 있다)
  denied,

  /// 다시 묻지 않음으로 거부함 → 앱 설정에서 켜야 한다 (아이폰은 한 번 거부하면 이쪽)
  deniedForever,

  /// 휴대폰 위치(GPS) 자체가 꺼져 있음 → 휴대폰 위치 설정에서 켜야 한다
  serviceOff;

  bool get blocked => this == denied || this == deniedForever || this == serviceOff;
}

/// 매장 목록이 비어 있는 이유. 시트에 이유와 다음에 할 일을 알려 준다
enum NearbyEmptyReason {
  /// 등록한 기프티콘이 하나도 없음
  noGifticon,

  /// 등록한 것은 있지만 모두 썼거나 기한이 지남
  noUsable,

  /// 아직 찾기 전이거나 찾는 중
  searching,

  /// 인터넷 문제 등으로 찾지 못함
  failed,

  /// 찾았는데 근처에 없음
  noPlace,
}

/// 주변 매장 탭의 상태와 동작.
///
/// 지도는 탭을 처음 열 때 만든다. 앱을 켜자마자 위치 권한을 묻지 않게 하려는 것.
class NearbyViewModel extends BaseViewModel {
  NearbyViewModel(this._shell, this._repository, this._places);

  /// 하단 탭에서 이 탭의 순서
  static const tab = 1;

  /// 위치를 못 받을 때 보여 줄 곳 (서울시청)
  static const fallbackCenter = NLatLng(37.5666, 126.9784);

  final ShellViewModel _shell;
  RxInt get _tabIndex => _shell.index;
  final GifticonRepository _repository;
  final KakaoPlaceApi _places;

  /// 지도를 이만큼(m) 옮기면 "이 위치에서 매장 검색" 버튼을 보여 준다
  static const researchDistance = 500.0;

  /// 매장을 찾는 반경(m). 지도에 연한 원으로도 보여 준다
  static const searchRadius = 1000;

  /// 내 위치 버튼·핀을 눌렀을 때 확대할 정도 (이미 더 확대해 있으면 그대로). 처음 지도는 15
  static const nearZoom = 16.0;

  /// 지도가 핀으로 뒤덮이지 않게 브랜드마다 가까운 몇 곳만 찍는다
  static const perShop = 5;

  /// 지도 키가 있어야 지도를 띄운다. 테스트·키 없는 로컬 실행에서는 안내만 보여 준다.
  bool get mapAvailable => AppEnv.naverMapClientId.isNotEmpty;

  final opened = false.obs;
  final access = LocationAccess.unknown.obs;

  /// 마지막 검색으로 찾은 매장들 (저장하지 않고 메모리에만)
  final places = <NearbyPlace>[].obs;

  /// 위쪽 필터에서 고른 브랜드. null이면 전체
  final filter = RxnString();

  /// 필터를 거쳐 지도에 찍을 매장들
  final visible = <NearbyPlace>[].obs;

  /// 지도를 멀리 옮겨서 "이 위치에서 매장 검색" 버튼을 보여 줄지
  final canResearch = false.obs;

  /// 핀을 눌러 고른 매장
  final selected = Rxn<NearbyPlace>();
  final searching = false.obs;

  /// 한 번이라도 검색을 마쳤는지 (주변에 매장이 없다는 안내용)
  final searchedOnce = false.obs;

  /// 마지막 검색이 통째로 실패했는지 (근처에 매장이 없는 것과 구분하려고)
  final searchFailed = false.obs;

  /// 매장 목록이 비었을 때 그 이유
  NearbyEmptyReason get emptyReason {
    if (_repository.items.isEmpty) return NearbyEmptyReason.noGifticon;
    if (_usable.isEmpty) return NearbyEmptyReason.noUsable;
    if (searching.value) return NearbyEmptyReason.searching;
    if (searchFailed.value || !_places.available) return NearbyEmptyReason.failed;
    return searchedOnce.value ? NearbyEmptyReason.noPlace : NearbyEmptyReason.searching;
  }

  /// 마지막으로 받은 내 위치
  final me = Rxn<NLatLng>();

  NaverMapController? _map;
  NLatLng? _lastSearch;

  /// 지금 지도 가운데
  NLatLng? _center;

  /// 내 위치 버튼을 눌러 지도가 옮겨지면, 멈춘 자리에서 바로 검색한다
  bool _searchOnNextIdle = false;

  late final AppLifecycleListener _lifecycle;

  /// 앱이 화면에서 내려가 있는지 (홈 화면으로 나감, 다른 앱으로 전환, 화면 꺼짐)
  bool _hidden = false;

  @override
  void onInit() {
    super.onInit();
    opened.value = _tabIndex.value == tab;
    ever(_tabIndex, (_) => _syncTracking());
    _lifecycle = AppLifecycleListener(
      onHide: () {
        _hidden = true;
        _syncTracking();
      },
      onShow: () {
        _hidden = false;
        _syncTracking();
        // 설정 화면에서 권한·위치를 켜고 돌아왔을 수 있다
        _refreshAccess();
      },
    );
    // 기프티콘을 쓰거나 새로 넣으면 찍을 브랜드가 바뀐다
    ever(_repository.items, (_) {
      final last = _lastSearch;
      if (last != null) _search(last);
      if (filter.value != null && !shops.contains(filter.value)) filter.value = null;
    });
    everAll([places, filter], (_) => _applyFilter());
  }

  @override
  void onClose() {
    _lifecycle.dispose();
    super.onClose();
  }

  /// 필터에 띄울 브랜드: 쓸 수 있는 기프티콘의 교환처, 가나다순
  List<String> get shops => ({for (final g in _usable) g.shop}.toList()..sort());

  void setFilter(String? shop) => filter.value = shop;

  /// 바코드 화면의 "근처 매장"에서 왔을 때: 그 브랜드만 보여 준다
  void showShop(String shop) {
    opened.value = true;
    filter.value = shops.contains(shop) ? shop : null;
  }

  void _applyFilter() {
    final shop = filter.value;
    visible.assignAll(shop == null ? places : places.where((p) => p.shop == shop));
    final picked = selected.value;
    if (picked != null && !visible.any((p) => p.id == picked.id)) selected.value = null;
  }

  List<Gifticon> get _usable {
    final today = DateTime.now();
    return _repository.items.where((g) => g.isUsable(today)).toList();
  }

  /// 이 매장에서 쓸 수 있는 기프티콘. 유효기간이 가까운 것부터
  List<Gifticon> usableAt(NearbyPlace place) =>
      _usable.where((g) => g.shop == place.shop).toList()..sort((a, b) => a.expiresAt.compareTo(b.expiresAt));

  /// 핀 색을 정하는 종류 (그 교환처 기프티콘의 종류)
  GifticonCategory categoryOf(String shop) =>
      _repository.items.firstWhereOrNull((g) => g.shop == shop)?.category ?? GifticonCategory.other;

  /// 지도가 멈췄을 때. 카카오 호출을 아끼려고 자동으로 찾지 않고, 멀리 옮겼으면 검색 버튼만 띄운다.
  ///
  /// 자동으로 찾는 건 두 번뿐: 처음 내 위치를 받았을 때(위치를 못 쓰면 처음 멈춘 곳), 내 위치 버튼을 눌렀을 때
  void onCameraIdle(NLatLng center) {
    _center = center;
    if (!_places.available) return;
    final last = _lastSearch;
    final far = last == null || last.distanceTo(center) >= researchDistance;
    if (_searchOnNextIdle) {
      _searchOnNextIdle = false;
      if (far) return searchHere();
    }
    if (last == null) {
      // 위치를 쓸 수 없으면 내 위치를 기다리지 않고 지금 보이는 곳에서 찾는다
      if (access.value.blocked) searchHere();
      return;
    }
    // 쓸 수 있는 기프티콘이 없으면 찾을 매장도 없으니 검색 버튼을 띄우지 않는다
    canResearch.value = far && _usable.isNotEmpty;
  }

  /// 지도에 반경 원을 그릴 가운데: 검색 버튼이 떠 있을 때만, 버튼을 누르면 찾을 곳(지금 지도 가운데)
  NLatLng? get searchArea => canResearch.value && !searching.value ? _center : null;

  /// 검색 버튼으로 막 찾기 시작한 곳. 지도가 그곳을 다 보여 주며 멈추면 반경 원을 한 번 보여 준다
  NLatLng? _justSearched;

  /// 막 찾기 시작한 곳을 한 번만 꺼낸다
  NLatLng? takeJustSearched() {
    final area = _justSearched;
    _justSearched = null;
    return area;
  }

  /// "이 위치에서 매장 검색" 버튼: 찾는 반경(1km)이 화면에 다 들어오게 지도를 맞추고 찾는다
  void onResearchPressed() {
    final center = _center;
    final map = _map;
    if (center == null || map == null) return;
    searchHere();
    _justSearched = center;
    final r = searchRadius.toDouble();
    final area = NLatLngBounds.from([
      center.offsetByMeter(northMeter: r, eastMeter: r),
      center.offsetByMeter(northMeter: -r, eastMeter: -r),
    ]);
    // 위쪽은 브랜드 필터·안내에 가리지 않게 더 띄운다
    map.updateCamera(NCameraUpdate.fitBounds(area, padding: const EdgeInsets.fromLTRB(20, 110, 20, 20)));
  }

  /// 매장을 찾아 지도에 보여 준다 (처음, 내 위치 버튼 뒤, 검색 버튼)
  void searchHere() {
    final center = _center;
    if (center == null || !_places.available) return;
    canResearch.value = false;
    _lastSearch = center;
    _search(center);
  }

  /// 핀이나 목록에서 매장을 눌렀을 때: 시트를 그 매장 화면으로 바꾸고, 매장을 보이는 지도 가운데로 옮기며 확대한다
  Future<void> focus(NearbyPlace place) async {
    select(place);
    final map = _map;
    if (map == null) return;
    final zoom = math.max((await map.getCameraPosition()).zoom, nearZoom);
    // 현재 위치 따라가기를 풀어야 지도가 내 위치로 되돌아가지 않는다
    if (map.locationTrackingMode == NLocationTrackingMode.follow) {
      map.setLocationTrackingMode(NLocationTrackingMode.noFollow);
    }
    final update = NCameraUpdate.scrollAndZoomTo(target: NLatLng(place.lat, place.lng), zoom: zoom)
      // 지도 안쪽 여백이 중간 높이 시트 위까지라 기본(가운데)이 곧 보이는 지도 가운데
      ..setAnimation(duration: const Duration(milliseconds: 500));
    await map.updateCamera(update);
  }

  Future<void> _search(NLatLng center) async {
    final shops = {for (final g in _usable) g.shop};
    if (shops.isEmpty) {
      places.clear();
      canResearch.value = false;
      return;
    }
    searching.value = true;
    var failed = 0;
    final found = <String, NearbyPlace>{};
    try {
      final results = await Future.wait(
        shops.map((shop) async {
          try {
            return (await _places.searchShop(
              shop,
              lat: center.latitude,
              lng: center.longitude,
              radius: searchRadius,
            )).take(perShop).toList();
          } catch (_) {
            failed++;
            return const <NearbyPlace>[];
          }
        }),
      );
      for (final p in results.expand((r) => r)) {
        found.putIfAbsent(p.id, () => p);
      }
    } finally {
      searching.value = false;
    }
    // 그사이 지도를 다른 곳으로 옮겼으면 옛 결과는 버린다
    if (_lastSearch != center) return;
    searchFailed.value = failed == shops.length;
    if (searchFailed.value) AppToast.show('주변 매장을 불러오지 못했어요');
    places.assignAll(found.values);
    searchedOnce.value = true;
    if (selected.value != null && !found.containsKey(selected.value!.id)) selected.value = null;
  }

  void select(NearbyPlace? place) => selected.value = place;

  /// 주변 매장 탭을 보고 있는지
  bool get onTab => _tabIndex.value == tab;

  /// 아래 목록 시트를 펼쳤는지. 펼치면 하단 메뉴를 숨겨 목록이 화면 끝까지 보이게 한다
  void onSheetExpanded(bool expanded) => _shell.navHiddenOn.value = expanded ? tab : null;

  bool get sheetExpanded => _shell.navHiddenOn.value == tab;

  /// 목록에 보일 매장: 가까운 순. 내 위치를 알면 내 위치에서, 모르면 검색한 곳에서 잰 거리로
  List<NearbyPlace> get sorted => [...visible]..sort((a, b) => _distanceOf(a).compareTo(_distanceOf(b)));

  double _distanceOf(NearbyPlace place) {
    final here = me.value;
    return here == null ? place.distance.toDouble() : here.distanceTo(NLatLng(place.lat, place.lng));
  }

  /// 매장까지 거리 글자. 내 위치를 모르면 검색한 곳에서 잰 거리
  String distanceLabel(NearbyPlace place) => _format(_distanceOf(place).round());

  static String _format(int m) => m < 1000 ? '${m}m' : '${(m / 1000).toStringAsFixed(1)}km';

  void onLocated(NLatLng latLng) {
    me.value = latLng;
    // 처음 위치를 받으면 그 자리에서 한 번 찾는다
    if (_lastSearch == null && _places.available) {
      _lastSearch = latLng;
      _search(latLng);
    }
  }

  /// 내 위치에서 매장까지 거리. 위치를 아직 모르면 null
  String? distanceText(NearbyPlace place) {
    final here = me.value;
    if (here == null) return null;
    final m = here.distanceTo(NLatLng(place.lat, place.lng)).round();
    return m < 1000 ? '${m}m' : '${(m / 1000).toStringAsFixed(1)}km';
  }

  void openAdd() => Get.toNamed(Routes.gifticonAdd);

  void openGifticon(Gifticon g) => Get.toNamed(Routes.gifticonDetail, arguments: g.id);

  void attach(NaverMapController map) {
    _map = map;
    followMe(explain: true);
  }

  /// 권한 창을 띄우는 중인지 (그사이 앱이 잠깐 가려져도 다시 확인하지 않게)
  bool _requesting = false;

  /// 이번에 앱을 켠 뒤 권한 안내 창을 보여 줬는지 (지도를 열 때마다 귀찮게 묻지 않게 한 번만)
  bool _explained = false;

  /// 내 위치로 지도를 옮기고 따라간다. 위치를 쓸 수 없으면 그 이유를 [access]에 남긴다.
  ///
  /// [explain]: 처음 지도를 열 때는 휴대폰 권한 창 전에 왜 필요한지 먼저 설명한다.
  /// 안내 띠의 "권한 켜기"처럼 사용자가 직접 누른 경우는 바로 권한 창을 띄운다.
  ///
  /// 권한은 geolocator로 직접 묻는다. 네이버 지도 패키지(1.4.4)는 Android에서 권한 창의 응답을 받지 못해
  /// 허용해도 화면을 다시 열 때까지 위치가 안 뜨고, 거부하면 계속 기다리기만 한다.
  Future<void> followMe({bool explain = false, bool zoomIn = false}) async {
    final map = _map;
    if (map == null || _requesting) return;
    _requesting = true;
    try {
      access.value = await _askAccess(explain: explain);
    } finally {
      _requesting = false;
    }
    if (access.value.blocked) {
      _stopTracking();
      // 위치를 못 쓰면 내 위치를 기다리지 않고 지금 보이는 곳에서 찾는다
      if (_lastSearch == null) searchHere();
      return;
    }
    await _startFollowing(map, zoomIn: zoomIn);
  }

  /// 위치를 쓸 수 있는지 확인하고, 필요하면 권한을 묻는다.
  Future<LocationAccess> _askAccess({required bool explain}) async {
    if (!await Geolocator.isLocationServiceEnabled()) return LocationAccess.serviceOff;
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      if (explain && !_explained) {
        _explained = true;
        final ok = await AppConfirmSheet.show(
          header: const _LocationHeader(),
          title: '가까운 매장을 찾아 드릴게요',
          description:
              '위치를 허용하면 가진 기프티콘을 쓸 수 있는 근처 매장을 지도에 보여 드려요. '
              '위치는 매장을 찾을 때만 쓰고 저장하지 않아요.',
          confirmLabel: '위치 허용하기',
          cancelLabel: '나중에',
        );
        if (ok != true) return LocationAccess.denied;
      }
      permission = await Geolocator.requestPermission();
    }
    return _accessOf(permission);
  }

  static LocationAccess _accessOf(LocationPermission p) => switch (p) {
    LocationPermission.denied => LocationAccess.denied,
    LocationPermission.deniedForever => LocationAccess.deniedForever,
    LocationPermission.whileInUse ||
    LocationPermission.always ||
    LocationPermission.unableToDetermine => LocationAccess.granted,
  };

  /// 앱으로 돌아왔을 때: 묻지 않고 지금 상태만 다시 확인한다.
  /// - 설정에서 켜고 왔으면 → 안내 띠를 내리고 내 위치를 보여 준다
  /// - 설정에서 껐으면 → 추적을 멈추고 안내 띠를 띄운다
  Future<void> _refreshAccess() async {
    final map = _map;
    if (map == null || _requesting || access.value == LocationAccess.unknown) return;
    final now = await Geolocator.isLocationServiceEnabled()
        ? _accessOf(await Geolocator.checkPermission())
        : LocationAccess.serviceOff;
    if (now == access.value) return;
    final wasBlocked = access.value.blocked;
    access.value = now;
    if (now.blocked) {
      _stopTracking();
    } else if (wasBlocked && _tabIndex.value == tab) {
      await _startFollowing(map);
    }
  }

  /// [zoomIn]: 내 위치 버튼을 누른 경우 내 주변이 잘 보이게 확대한다
  Future<void> _startFollowing(NaverMapController map, {bool zoomIn = false}) async {
    // 처음이 아니면 옮겨 간 내 위치에서 바로 찾는다 (처음은 onLocated가 찾는다)
    if (_lastSearch != null) _searchOnNextIdle = true;
    final following = map.locationTrackingMode == NLocationTrackingMode.follow;
    // 확대하거나 이미 따라가는 중이면(같은 모드로 다시 설정하면 무시된다) 카메라를 직접 내 위치로 옮긴다.
    // 따라가기를 켠 뒤에 카메라를 옮기면 따라가기가 풀리므로, 옮긴 다음에 켠다.
    if (zoomIn || following) {
      final here = await map.getLocationOverlay().getPosition();
      // 아직 위치를 한 번도 못 받았으면(0,0) 따라가기에 맡긴다
      if (here.latitude != 0 || here.longitude != 0) {
        final zoom = zoomIn ? math.max((await map.getCameraPosition()).zoom, nearZoom) : null;
        await map.updateCamera(NCameraUpdate.scrollAndZoomTo(target: here, zoom: zoom));
      }
    }
    if (!following) map.setLocationTrackingMode(NLocationTrackingMode.follow);
  }

  void _stopTracking() {
    _trackingPaused = false;
    final map = _map;
    if (map != null && map.locationTrackingMode != NLocationTrackingMode.none) {
      map.setLocationTrackingMode(NLocationTrackingMode.none);
    }
  }

  /// 안내 띠의 버튼: 상태에 따라 권한 창 / 앱 설정 / 휴대폰 위치 설정
  Future<void> fixAccess() async {
    switch (access.value) {
      case LocationAccess.deniedForever:
        await Geolocator.openAppSettings();
      case LocationAccess.serviceOff:
        await Geolocator.openLocationSettings();
      case _:
        await followMe(zoomIn: true);
    }
  }

  /// 위치 추적을 잠시 멈췄는지 (다시 켤 때 쓰려고)
  bool _trackingPaused = false;

  /// 이 탭을 보고 있고 앱이 화면에 떠 있을 때만 GPS·나침반을 켠다. 지도(보던 곳·핀·카드)는 그대로 둔다.
  ///
  /// - 하단 탭은 화면을 숨겨 두기만 해서(IndexedStack) 다른 탭에 가도 지도가 살아 있다.
  /// - 네이버 지도 패키지는 앱이 뒤로 가면 받는 쪽만 멈추고 휴대폰의 위치 측정은 그대로 둔다.
  /// 그래서 두 경우 모두 여기서 추적 자체를 끈다.
  void _syncTracking() {
    final active = _tabIndex.value == tab && !_hidden;
    if (_tabIndex.value == tab) opened.value = true;
    final map = _map;
    if (map == null) return;
    if (!active) {
      if (map.locationTrackingMode == NLocationTrackingMode.none) return;
      _trackingPaused = true;
      map.setLocationTrackingMode(NLocationTrackingMode.none);
    } else if (_trackingPaused) {
      // 돌아오면 다시 켠다. 사용자가 옮겨 둔 지도는 끌고 가지 않게 "따라가지 않기"로
      _trackingPaused = false;
      if (access.value == LocationAccess.granted) map.setLocationTrackingMode(NLocationTrackingMode.noFollow);
    }
  }
}

/// 권한 안내 창 위의 그림: 초록 동그라미 안 위치 아이콘
class _LocationHeader extends StatelessWidget {
  const _LocationHeader();

  @override
  Widget build(BuildContext context) => Center(
    child: Container(
      width: 64,
      height: 64,
      decoration: const BoxDecoration(color: AppColors.brandSoft, shape: BoxShape.circle),
      child: const Icon(Icons.near_me_rounded, size: 30, color: AppColors.brand),
    ),
  );
}
