import 'package:flutter_naver_map/flutter_naver_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:getx_starter_kit/getx_starter_kit.dart';
import 'package:yeogicon/core/config/app_env.dart';

/// 위치 권한 상태
enum LocationAccess { unknown, granted, denied, deniedForever }

/// 주변 매장 탭의 상태와 동작.
///
/// 지도는 탭을 처음 열 때 만든다. 앱을 켜자마자 위치 권한을 묻지 않게 하려는 것.
class NearbyViewModel extends BaseViewModel {
  NearbyViewModel(this._tabIndex);

  /// 하단 탭에서 이 탭의 순서
  static const tab = 1;

  /// 위치를 못 받을 때 보여 줄 곳 (서울시청)
  static const fallbackCenter = NLatLng(37.5666, 126.9784);

  final RxInt _tabIndex;

  /// 지도 키가 있어야 지도를 띄운다. 테스트·키 없는 로컬 실행에서는 안내만 보여 준다.
  bool get mapAvailable => AppEnv.naverMapClientId.isNotEmpty;

  final opened = false.obs;
  final access = LocationAccess.unknown.obs;

  NaverMapController? _map;

  @override
  void onInit() {
    super.onInit();
    opened.value = _tabIndex.value == tab;
    ever(_tabIndex, (int i) {
      if (i == tab) opened.value = true;
    });
  }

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
}
