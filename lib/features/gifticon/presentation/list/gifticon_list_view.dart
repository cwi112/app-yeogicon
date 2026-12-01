import 'package:get/get.dart';
import 'package:getx_starter_kit/getx_starter_kit.dart';
import 'package:yeogicon/core/theme/app_colors.dart';
import 'package:yeogicon/core/theme/app_dimens.dart';
import 'package:yeogicon/core/theme/app_text_styles.dart';
import 'package:yeogicon/core/ui.dart';
import 'package:yeogicon/features/gifticon/presentation/list/gifticon_list_view_model.dart';
import 'package:yeogicon/features/gifticon/presentation/widgets/expiry_strip.dart';
import 'package:yeogicon/features/gifticon/presentation/widgets/gifticon_coupon_card.dart';
import 'package:yeogicon/shared/widgets/app_button.dart';
import 'package:yeogicon/shared/widgets/app_tab_bar.dart';
import 'package:yeogicon/shared/widgets/empty_view.dart';

/// 홈: 첫 문장 → 2주 막대 → 밀어서 넘기는 탭(쓸 수 있음 · 사용함 · 기한 지남), 아래에 추가 버튼
///
/// 목록을 올리면 위쪽(첫 문장·막대)은 같이 올라가고 탭 머리는 화면 위에 붙어 남는다.
class GifticonListView extends BaseView<GifticonListViewModel> {
  const GifticonListView({super.key});

  @override
  PreferredSizeWidget? appBar(BuildContext context) => null;

  @override
  Color? pageColor(BuildContext context) => AppColors.canvas;

  @override
  Widget body(BuildContext context) {
    // 추가 버튼은 목록 위에 띄우지 않고 아래 고정 영역에 둔다 (카드가 버튼 사이로 비치지 않게)
    return Column(
      children: [
        Expanded(
          child: NestedScrollView(
            headerSliverBuilder: (context, _) => [
              SliverToBoxAdapter(child: _Header(onBell: controller.openNotifications)),
              SliverToBoxAdapter(child: Obx(() => _Headline(count: controller.dueThisWeek))),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(AppDimens.pageGutter, 16, AppDimens.pageGutter, 10),
                  child: Obx(() => ExpiryStrip(today: controller.today, counts: controller.stripCounts)),
                ),
              ),
              SliverOverlapAbsorber(
                handle: NestedScrollView.sliverOverlapAbsorberHandleFor(context),
                sliver: SliverPersistentHeader(
                  pinned: true,
                  delegate: _PinnedTabs(
                    child: Obx(() => AppTabBar(controller: controller.tabController, labels: controller.tabLabels)),
                  ),
                ),
              ),
            ],
            body: TabBarView(
              controller: controller.tabController,
              children: [for (final t in GifticonTab.values) _TabPage(tab: t, controller: controller)],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(AppDimens.pageGutter, 8, AppDimens.pageGutter, 12),
          child: AppButton(label: '기프티콘 추가', icon: Icons.add_rounded, onPressed: controller.openAdd),
        ),
      ],
    );
  }
}

/// 탭 머리를 화면 위에 붙여 두는 자리. 뒤로 지나가는 카드가 비치지 않게 바탕색을 칠한다.
class _PinnedTabs extends SliverPersistentHeaderDelegate {
  _PinnedTabs({required this.child});

  final Widget child;

  static const double _height = AppTabBar.height + 8;

  @override
  double get minExtent => _height;

  @override
  double get maxExtent => _height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) => ColoredBox(
        color: AppColors.canvas,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppDimens.textGutter - 8, 0, AppDimens.textGutter, 8),
          child: Align(alignment: Alignment.centerLeft, child: child),
        ),
      );

  @override
  bool shouldRebuild(_PinnedTabs old) => old.child != child;
}

/// 탭 한 장. 탭마다 스크롤 위치를 따로 기억한다(PageStorageKey).
class _TabPage extends StatelessWidget {
  const _TabPage({required this.tab, required this.controller});

  final GifticonTab tab;
  final GifticonListViewModel controller;

  @override
  Widget build(BuildContext context) {
    return Builder(
      builder: (context) => Obx(() {
        final items = controller.itemsOf(tab);
        return CustomScrollView(
          key: PageStorageKey(tab),
          slivers: [
            SliverOverlapInjector(handle: NestedScrollView.sliverOverlapAbsorberHandleFor(context)),
            if (items.isEmpty)
              SliverFillRemaining(hasScrollBody: false, child: _EmptyTab(tab: tab))
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(AppDimens.pageGutter, 4, AppDimens.pageGutter, 16),
                sliver: SliverList.separated(
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const Height(10),
                  itemBuilder: (_, i) => GifticonCouponCard(
                    gifticon: items[i],
                    today: controller.today,
                    onTap: () => controller.openDetail(items[i]),
                  ),
                ),
              ),
          ],
        );
      }),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onBell});

  final VoidCallback onBell;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppDimens.textGutter, 8, 8, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text.rich(
            TextSpan(children: [
              const TextSpan(text: '여기'),
              TextSpan(text: '콘', style: AppTextStyles.logo.copyWith(color: AppColors.brand)),
            ]),
            style: AppTextStyles.logo,
          ),
          const Spacer(),
          IconButton(
            onPressed: onBell,
            tooltip: '알림',
            icon: const Icon(Icons.notifications_none_rounded, size: AppDimens.iconSize, color: AppColors.primary),
          ),
        ],
      ),
    );
  }
}

class _Headline extends StatelessWidget {
  const _Headline({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final text = count == 0 ? '일주일 안에 만료되는\n기프티콘이 없어요' : '일주일 안에 쓸\n기프티콘이 $count개 있어요';
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppDimens.textGutter, 6, AppDimens.textGutter, 0),
      child: Text(text, style: AppTextStyles.display),
    );
  }
}

class _EmptyTab extends StatelessWidget {
  const _EmptyTab({required this.tab});

  final GifticonTab tab;

  @override
  Widget build(BuildContext context) {
    final (icon, title, description) = switch (tab) {
      GifticonTab.available => (Icons.confirmation_number_outlined, '쓸 수 있는 기프티콘이 없어요', '받은 기프티콘 이미지를 추가해 보세요'),
      GifticonTab.used => (Icons.check_circle_outline_rounded, '사용한 기프티콘이 없어요', null),
      GifticonTab.expired => (Icons.event_busy_rounded, '기한이 지난 기프티콘이 없어요', null),
    };
    return EmptyView(icon: icon, title: title, description: description);
  }
}
