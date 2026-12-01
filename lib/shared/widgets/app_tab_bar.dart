import 'package:yeogicon/core/theme/app_colors.dart';
import 'package:yeogicon/core/theme/app_text_styles.dart';
import 'package:yeogicon/core/ui.dart';

/// 밀어서 넘기는 탭의 머리. TabBarView와 같은 [controller]를 쓰면
/// 화면을 옆으로 밀 때 아래 밑줄이 손가락을 따라 미끄러진다.
///
/// 글자 길이만큼만 차지하고 왼쪽부터 놓인다. 글자와 밑줄은 탭 안에서 가로 가운데
class AppTabBar extends StatelessWidget implements PreferredSizeWidget {
  const AppTabBar({super.key, required this.controller, required this.labels});

  final TabController controller;
  final List<String> labels;

  static const double height = 44;

  @override
  Size get preferredSize => const Size.fromHeight(height);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: TabBar(
        controller: controller,
        isScrollable: true,
        tabAlignment: TabAlignment.start,
        padding: EdgeInsets.zero,
        labelPadding: const EdgeInsets.symmetric(horizontal: 8),
        indicatorSize: TabBarIndicatorSize.label,
        indicator: const UnderlineTabIndicator(
          borderSide: BorderSide(color: AppColors.primary, width: 2),
          insets: EdgeInsets.only(bottom: 4),
        ),
        dividerColor: Colors.transparent,
        labelColor: AppColors.primary,
        unselectedLabelColor: AppColors.muted,
        labelStyle: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700),
        unselectedLabelStyle: AppTextStyles.body,
        overlayColor: WidgetStateProperty.all(Colors.transparent),
        splashFactory: NoSplash.splashFactory,
        tabs: [for (final label in labels) Tab(height: height, text: label)],
      ),
    );
  }
}
