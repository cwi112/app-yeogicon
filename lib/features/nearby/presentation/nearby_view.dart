import 'dart:ui' show ImageFilter;

import 'package:flutter_naver_map/flutter_naver_map.dart';
import 'package:get/get.dart';
import 'package:getx_starter_kit/getx_starter_kit.dart';
import 'package:yeogicon/core/theme/app_colors.dart';
import 'package:yeogicon/core/theme/app_text_styles.dart';
import 'package:yeogicon/core/ui.dart';
import 'package:yeogicon/features/nearby/presentation/my_location_marker.dart';
import 'package:yeogicon/features/nearby/presentation/nearby_view_model.dart';
import 'package:yeogicon/shared/widgets/app_bottom_nav.dart';
import 'package:yeogicon/shared/widgets/empty_view.dart';

/// 주변 매장 탭. 네이버 지도에 내 위치를 보여 준다. (매장 검색은 다음 단계)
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
  Future<void> _onMapReady(NaverMapController map) async {
    final marker = await MyLocationMarker.create(context);
    if (!mounted) return;
    map.setMyLocationTracker(YeogiconLocationTracker(marker: marker));
    widget.vm.attach(map);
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
        ),
        Positioned(
          right: 16,
          bottom: bottom,
          child: _GlassCircleButton(
            icon: Icons.my_location_rounded,
            tooltip: '내 위치로',
            onPressed: widget.vm.followMe,
          ),
        ),
        Positioned(
          left: 16,
          right: 16,
          top: insets.top + 12,
          child: Obx(
            () => _AccessBanner(
              widget.vm.access.value,
              onRetry: widget.vm.followMe,
              onOpenSettings: widget.vm.openSettings,
            ),
          ),
        ),
      ],
    );
  }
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
    return Material(
      color: AppColors.paper,
      borderRadius: BorderRadius.circular(18),
      elevation: 0,
      shadowColor: Colors.transparent,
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
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [BoxShadow(color: Color(0x2917202E), blurRadius: 18, offset: Offset(0, 6))],
          ),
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
