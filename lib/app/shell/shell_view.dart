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
class ShellView extends BaseView<ShellViewModel> {
  const ShellView({super.key});

  static const _items = [
    AppBottomNavItem(icon: Icons.confirmation_number_outlined, label: '내 기프티콘'),
    AppBottomNavItem(icon: Icons.place_outlined, label: '주변 매장'),
    AppBottomNavItem(icon: Icons.settings_outlined, label: '설정'),
  ];

  @override
  PreferredSizeWidget? appBar(BuildContext context) => null;

  @override
  Color? pageColor(BuildContext context) => AppColors.canvas;

  /// 각 탭이 자기 SafeArea를 가지므로 여기서는 겹쳐 두지 않는다.
  @override
  bool get useSafeArea => false;

  @override
  Widget body(BuildContext context) => Obx(
        () => IndexedStack(
          index: controller.index.value,
          children: const [GifticonListView(), NearbyView(), SettingsView()],
        ),
      );

  @override
  Widget? bottomNavigationBar(BuildContext context) => Obx(
        () => AppBottomNav(items: _items, currentIndex: controller.index.value, onTap: controller.select),
      );
}
