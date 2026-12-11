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

  NearbyViewModel get vm => widget.vm;

  Future<void> _onMapReady(NaverMapController map) async {
    _map = map;
    final marker = await MyLocationMarker.create(context);
    if (!mounted) return;
    map.setMyLocationTracker(YeogiconLocationTracker(marker: marker, onLocated: vm.onLocated));
    _placesWorker = ever(vm.places, (_) => _drawPins());
    vm.attach(map);
    _onCameraIdle();
  }

  Future<void> _onCameraIdle() async {
    final map = _map;
    if (map == null) return;
    final camera = await map.getCameraPosition();
    vm.onCameraIdle(camera.target);
  }

  /// 매장 목록이 바뀌면 핀을 모두 지우고 다시 찍는다
  Future<void> _drawPins() async {
    final map = _map;
    if (map == null) return;
    final markers = <NMarker>{};
    for (final place in vm.places) {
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
      )..setOnTapListener((_) => vm.select(place));
      markers.add(marker);
    }
    await map.clearOverlays(type: NOverlayType.marker);
    if (markers.isNotEmpty) await map.addOverlayAll(markers);
  }

  @override
  void dispose() {
    _placesWorker?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final insets = MediaQuery.paddingOf(context);
    final bottom = insets.bottom + AppBottomNav.contentInset;
    return Stack(
      children: [
        NaverMap(
          options: NaverMapViewOptions(
            initialCameraPosition: const NCameraPosition(target: NearbyViewModel.fallbackCenter, zoom: 15),
            locale: const Locale('ko'),
            // 네이버 로고·축척이 하단 메뉴에 가리지 않게
            contentPadding: EdgeInsets.only(top: insets.top, bottom: bottom - 12),
            logoAlign: NLogoAlign.leftBottom,
            tiltGesturesEnable: false,
          ),
          onMapReady: _onMapReady,
          onCameraIdle: _onCameraIdle,
          onMapTapped: (_, _) => vm.select(null),
        ),
        Positioned(
          left: 16,
          right: 16,
          bottom: bottom,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _GlassCircleButton(icon: Icons.my_location_rounded, tooltip: '내 위치로', onPressed: vm.followMe),
              Obx(() {
                final place = vm.selected.value;
                if (place == null) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: NearbyPlaceCard(
                    place: place,
                    category: vm.categoryOf(place.shop),
                    gifticons: vm.usableAt(place),
                    distance: vm.distanceText(place),
                    onOpen: vm.openGifticon,
                    onClose: () => vm.select(null),
                  ),
                );
              }),
            ],
          ),
        ),
        Positioned(
          left: 16,
          right: 16,
          top: insets.top + 12,
          child: Obx(() {
            final access = vm.access.value;
            if (access == LocationAccess.denied || access == LocationAccess.deniedForever) {
              return _AccessBanner(access, onRetry: vm.followMe, onOpenSettings: vm.openSettings);
            }
            final status = _statusTextOf(vm);
            return status == null ? const SizedBox.shrink() : Center(child: _StatusChip(status));
          }),
        ),
      ],
    );
  }
}

/// 위쪽 작은 상태 안내. 검색 중이거나 근처에 매장이 없을 때만
String? _statusTextOf(NearbyViewModel vm) {
  if (vm.searching.value && vm.places.isEmpty) return '주변 매장을 찾고 있어요';
  if (vm.searchedOnce.value && !vm.searching.value && vm.places.isEmpty) return '근처 1km 안에 쓸 수 있는 매장이 없어요';
  return null;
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
  const _AccessBanner(this.access, {required this.onRetry, required this.onOpenSettings});

  final LocationAccess access;
  final VoidCallback onRetry;
  final VoidCallback onOpenSettings;

  @override
  Widget build(BuildContext context) {
    final forever = access == LocationAccess.deniedForever;
    if (access != LocationAccess.denied && !forever) return const SizedBox.shrink();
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
              Expanded(
                child: Text(
                  forever ? '설정 > 여기콘 > 위치를 켜면\n가까운 매장을 보여 드려요' : '위치 권한을 켜면\n가까운 매장을 보여 드려요',
                  style: AppTextStyles.label.copyWith(color: AppColors.ink2, height: 1.4),
                ),
              ),
              // 다시 묻지 않음으로 거부했으면 권한 창이 뜨지 않으므로 설정 화면으로 보낸다
              TextButton(
                onPressed: forever ? onOpenSettings : onRetry,
                child: Text(
                  forever ? '설정 열기' : '권한 켜기',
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
