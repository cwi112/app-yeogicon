import 'package:flutter_naver_map/flutter_naver_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:getx_starter_kit/getx_starter_kit.dart';
import 'package:yeogicon/app/routes/app_routes.dart';
import 'package:yeogicon/core/config/app_env.dart';
import 'package:yeogicon/features/gifticon/data/models/gifticon.dart';
import 'package:yeogicon/features/gifticon/data/repositories/gifticon_repository.dart';
import 'package:yeogicon/features/nearby/data/kakao_place_api.dart';
import 'package:yeogicon/shared/feedback/app_toast.dart';

/// 위치 권한 상태
enum LocationAccess { unknown, granted, denied, deniedForever }

/// 주변 매장 탭의 상태와 동작.
///
/// 지도는 탭을 처음 열 때 만든다. 앱을 켜자마자 위치 권한을 묻지 않게 하려는 것.
class NearbyViewModel extends BaseViewModel {
  NearbyViewModel(this._tabIndex, this._repository, this._places);

  /// 하단 탭에서 이 탭의 순서
  static const tab = 1;

  /// 위치를 못 받을 때 보여 줄 곳 (서울시청)
  static const fallbackCenter = NLatLng(37.5666, 126.9784);

  final RxInt _tabIndex;
  final GifticonRepository _repository;
  final KakaoPlaceApi _places;

  /// 지도를 이만큼(m) 옮겨야 다시 검색한다
  static const researchDistance = 500.0;

  /// 지도가 핀으로 뒤덮이지 않게 브랜드마다 가까운 몇 곳만 찍는다
  static const perShop = 5;

  /// 지도 키가 있어야 지도를 띄운다. 테스트·키 없는 로컬 실행에서는 안내만 보여 준다.
  bool get mapAvailable => AppEnv.naverMapClientId.isNotEmpty;

  final opened = false.obs;
  final access = LocationAccess.unknown.obs;

  /// 지금 지도에 찍힌 매장들 (저장하지 않고 메모리에만)
  final places = <NearbyPlace>[].obs;

  /// 핀을 눌러 고른 매장
  final selected = Rxn<NearbyPlace>();
  final searching = false.obs;

  /// 한 번이라도 검색을 마쳤는지 (주변에 매장이 없다는 안내용)
  final searchedOnce = false.obs;

  /// 마지막으로 받은 내 위치
  final me = Rxn<NLatLng>();

  NaverMapController? _map;
  NLatLng? _lastSearch;

  @override
  void onInit() {
    super.onInit();
    opened.value = _tabIndex.value == tab;
    ever(_tabIndex, (int i) {
      if (i == tab) {
        opened.value = true;
        _resumeTracking();
      } else {
        _pauseTracking();
      }
    });
    // 기프티콘을 쓰거나 새로 넣으면 찍을 브랜드가 바뀐다
    ever(_repository.items, (_) {
      final last = _lastSearch;
      if (last != null) _search(last);
    });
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

  /// 지도가 멈추면 그 가운데를 기준으로 주변 매장을 찾는다. 조금 움직인 건 무시
  void onCameraIdle(NLatLng center) {
    if (!_places.available) return;
    final last = _lastSearch;
    if (last != null && last.distanceTo(center) < researchDistance) return;
    _lastSearch = center;
    _search(center);
  }

  Future<void> _search(NLatLng center) async {
    final shops = {for (final g in _usable) g.shop};
    if (shops.isEmpty) {
      places.clear();
      return;
    }
    searching.value = true;
    var failed = 0;
    final found = <String, NearbyPlace>{};
    try {
      final results = await Future.wait(
        shops.map((shop) async {
          try {
            return (await _places.searchShop(shop, lat: center.latitude, lng: center.longitude)).take(perShop).toList();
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
    if (failed == shops.length) AppToast.show('주변 매장을 불러오지 못했어요');
    places.assignAll(found.values);
    searchedOnce.value = true;
    if (selected.value != null && !found.containsKey(selected.value!.id)) selected.value = null;
  }

  void select(NearbyPlace? place) => selected.value = place;

  void onLocated(NLatLng latLng) => me.value = latLng;

  /// 내 위치에서 매장까지 거리. 위치를 아직 모르면 null
  String? distanceText(NearbyPlace place) {
    final here = me.value;
    if (here == null) return null;
    final m = here.distanceTo(NLatLng(place.lat, place.lng)).round();
    return m < 1000 ? '${m}m' : '${(m / 1000).toStringAsFixed(1)}km';
  }

  void openGifticon(Gifticon g) => Get.toNamed(Routes.gifticonDetail, arguments: g.id);

  void attach(NaverMapController map) {
    _map = map;
    followMe();
  }

  /// 내 위치로 지도를 옮기고 따라간다. 권한이 없으면 이때 묻는다.
  ///
  /// 권한은 geolocator로 직접 묻는다. 네이버 지도 패키지(1.4.4)는 Android에서 권한 창의 응답을 받지 못해
  /// 허용해도 화면을 다시 열 때까지 위치가 안 뜨고, 거부하면 계속 기다리기만 한다.
  Future<void> followMe() async {
    final map = _map;
    if (map == null) return;

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) permission = await Geolocator.requestPermission();
    switch (permission) {
      case LocationPermission.denied:
        access.value = LocationAccess.denied;
        return;
      case LocationPermission.deniedForever:
        access.value = LocationAccess.deniedForever;
        return;
      case LocationPermission.whileInUse || LocationPermission.always || LocationPermission.unableToDetermine:
        access.value = LocationAccess.granted;
    }

    // 같은 모드로 다시 설정하면 무시되므로, 이미 따라가는 중이면 카메라만 옮긴다.
    if (map.locationTrackingMode == NLocationTrackingMode.follow) {
      final here = await map.getLocationOverlay().getPosition();
      await map.updateCamera(NCameraUpdate.withParams(target: here));
      return;
    }
    map.setLocationTrackingMode(NLocationTrackingMode.follow);
  }

  /// 다시 묻지 않음으로 거부한 경우 앱 설정 화면을 연다.
  Future<void> openSettings() => Geolocator.openAppSettings();

  /// 다른 탭에 가 있는 동안 위치 추적을 멈췄는지
  bool _trackingPaused = false;

  /// 다른 탭으로 가면 GPS·나침반을 끈다. 지도(보던 곳·핀·카드)는 그대로 둔다.
  ///
  /// 하단 탭은 화면을 숨겨 두기만 해서(IndexedStack) 지도가 살아 있고,
  /// 네이버 지도 패키지는 앱 전체가 뒤로 갈 때만 추적을 멈추므로 여기서 직접 끈다.
  void _pauseTracking() {
    final map = _map;
    if (map == null || map.locationTrackingMode == NLocationTrackingMode.none) return;
    _trackingPaused = true;
    map.setLocationTrackingMode(NLocationTrackingMode.none);
  }

  /// 탭에 돌아오면 다시 켠다. 사용자가 옮겨 둔 지도는 끌고 가지 않게 "따라가지 않기"로 켠다.
  void _resumeTracking() {
    final map = _map;
    if (map == null || !_trackingPaused) return;
    _trackingPaused = false;
    if (access.value == LocationAccess.granted) map.setLocationTrackingMode(NLocationTrackingMode.noFollow);
  }
}
