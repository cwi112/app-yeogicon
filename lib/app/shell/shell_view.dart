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
/// 하단 메뉴는 화면 위에 떠 있어 목록이 그 뒤로 비쳐 지나간다. 각 탭 목록은 AppBottomNav.contentInset만큼 아래를 비운다.
class ShellView extends BaseView<ShellViewModel> {
  const ShellView({super.key});

  static const _items = [
    AppBottomNavItem(
      label: '내 기프티콘',
      icon: Icons.confirmation_number_outlined,
      activeIcon: Icons.confirmation_number,
      symbol: 'ticket',
      activeSymbol: 'ticket.fill',
    ),
    AppBottomNavItem(
      label: '주변 매장',
      icon: Icons.place_outlined,
      activeIcon: Icons.place,
      symbol: 'mappin.and.ellipse',
      activeSymbol: 'mappin.and.ellipse',
    ),
    AppBottomNavItem(
      label: '설정',
      icon: Icons.settings_outlined,
      activeIcon: Icons.settings,
      symbol: 'gearshape',
      activeSymbol: 'gearshape.fill',
    ),
  ];

  @override
  PreferredSizeWidget? appBar(BuildContext context) => null;

  @override
  Color? pageColor(BuildContext context) => AppColors.canvas;

  /// 각 탭이 자기 SafeArea를 가지므로 여기서는 겹쳐 두지 않는다.
  @override
  bool get useSafeArea => false;

  @override
  Widget body(BuildContext context) => Stack(
        children: [
          Obx(
            () => IndexedStack(
              index: controller.index.value,
              children: const [GifticonListView(), NearbyView(), SettingsView()],
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Obx(
              () => AppBottomNav(items: _items, currentIndex: controller.index.value, onTap: controller.select),
            ),
          ),
        ],
      );
}
