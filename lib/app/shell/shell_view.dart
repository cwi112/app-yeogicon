import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:get/get.dart';
import 'package:getx_starter_kit/getx_starter_kit.dart';
import 'package:yeogicon/app/shell/shell_view_model.dart';
import 'package:yeogicon/core/theme/app_colors.dart';
import 'package:yeogicon/core/ui.dart';
import 'package:yeogicon/features/gifticon/presentation/list/gifticon_list_view.dart';
import 'package:yeogicon/features/nearby/presentation/nearby_view.dart';
import 'package:yeogicon/features/settings/presentation/settings_view.dart';
import 'package:yeogicon/shared/widgets/app_bottom_nav.dart';

/// 하단 탭이 있는 첫 화면. 탭을 오가도 각 탭의 스크롤 위치가 유지되도록 IndexedStack을 쓴다.
///
/// 리퀴드 글라스 아이폰: 하단 메뉴가 화면 위에 떠 있어 목록이 그 뒤로 지나가고, 주변 매장 목록을 펼치면 아래로 숨는다.
/// 그 밖(iOS 26 미만, Android): 화면 맨 아래에 붙은 일반 하단 메뉴. 탭 화면은 그 위에서 끝나고 메뉴는 숨지 않는다.
class ShellView extends BaseView<ShellViewModel> {
  const ShellView({super.key});

  // 두 OS 모두 같은 아이콘을 쓴다. 아이폰 유리 바에도 애플 기본 아이콘(SF Symbols) 대신 이 아이콘을 그림으로 넣는다
  static const _items = [
    AppBottomNavItem(
      label: '내 기프티콘',
      // 티켓 모양
      icon: Icons.confirmation_number_outlined,
      activeIcon: Icons.confirmation_number_rounded,
    ),
    AppBottomNavItem(
      label: '주변 매장',
      // 가운데 구멍 뚫린 물방울 핀 (안 고름: 테두리만, 고름: 꽉 찬 핀)
      icon: LucideIcons.mapPin,
      activeIcon: Icons.location_on_rounded,
    ),
    AppBottomNavItem(label: '설정', icon: CupertinoIcons.gear_alt, activeIcon: CupertinoIcons.gear_alt_fill),
  ];

  @override
  PreferredSizeWidget? appBar(BuildContext context) => null;

  @override
  Color? pageColor(BuildContext context) => AppColors.canvas;

  /// 각 탭이 자기 SafeArea를 가지므로 여기서는 겹쳐 두지 않는다.
  @override
  bool get useSafeArea => false;

  Widget _tabs() => Obx(
    () =>
        IndexedStack(index: controller.index.value, children: const [GifticonListView(), NearbyView(), SettingsView()]),
  );

  Widget _nav() =>
      Obx(() => AppBottomNav(items: _items, currentIndex: controller.index.value, onTap: controller.select));

  @override
  Widget body(BuildContext context) {
    if (!AppBottomNav.floating) {
      // 일반 하단 메뉴: 탭 화면 아래에 붙인다. 메뉴가 아래 안전 영역을 맡으므로 탭 화면에서는 뺀다
      return Column(
        children: [
          Expanded(
            child: MediaQuery.removePadding(context: context, removeBottom: true, child: _tabs()),
          ),
          _nav(),
        ],
      );
    }
    return Stack(
      children: [
        _tabs(),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: Obx(() {
            final hidden = controller.navHidden;
            // 없애지 않고 아래로 밀어 숨긴다. 아이폰 유리 바는 없앴다 다시 만들면 고른 탭이 깜빡인다
            return IgnorePointer(
              ignoring: hidden,
              child: AnimatedSlide(
                offset: hidden ? const Offset(0, 1.5) : Offset.zero,
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeOutCubic,
                child: _nav(),
              ),
            );
          }),
        ),
      ],
    );
  }
}
