import 'package:get/get.dart';
import 'package:getx_starter_kit/getx_starter_kit.dart';
import 'package:yeogicon/core/theme/app_colors.dart';
import 'package:yeogicon/core/theme/app_dimens.dart';
import 'package:yeogicon/core/theme/app_text_styles.dart';
import 'package:yeogicon/core/ui.dart';
import 'package:yeogicon/features/gifticon/presentation/list/gifticon_list_view_model.dart';
import 'package:yeogicon/features/gifticon/presentation/widgets/gifticon_group_card.dart';
import 'package:yeogicon/shared/widgets/empty_view.dart';
import 'package:yeogicon/shared/widgets/app_bottom_nav.dart';
import 'package:yeogicon/shared/widgets/stub_tab_bar.dart';

/// 홈: 맨 위 로고·알림·추가 → 첫 문장 → 절취선 탭(전체 · 사용 가능 · 사용함 · 만료) → 이번 주 / 이번 달 묶음
///
/// 목록을 올리면 첫 문장은 같이 올라가고 탭은 화면 위에 붙어 남는다.
class GifticonListView extends BaseView<GifticonListViewModel> {
  const GifticonListView({super.key});

  @override
  PreferredSizeWidget? appBar(BuildContext context) => null;

  @override
  Color? pageColor(BuildContext context) => AppColors.canvas;

  @override
  Widget body(BuildContext context) {
    return NestedScrollView(
      headerSliverBuilder: (context, _) => [
        SliverToBoxAdapter(
          child: Obx(
            () => _Header(
              unread: controller.hasUnreadAlert,
              onBell: controller.openNotifications,
              onAdd: controller.openAdd,
            ),
          ),
        ),
        SliverToBoxAdapter(child: Obx(() => _Headline(count: controller.dueThisWeek))),
        const SliverToBoxAdapter(child: Height(18)),
        SliverOverlapAbsorber(
          handle: NestedScrollView.sliverOverlapAbsorberHandleFor(context),
          sliver: SliverPersistentHeader(
            pinned: true,
            delegate: _PinnedTabs(
              child: Obx(() => StubTabBar(controller: controller.tabController, tabs: controller.stubTabs)),
            ),
          ),
        ),
      ],
      body: TabBarView(
        controller: controller.tabController,
        children: [for (final t in GifticonTab.values) _TabPage(tab: t, controller: controller)],
      ),
    );
  }
}

/// 탭 머리를 화면 위에 붙여 두는 자리. 뒤로 지나가는 카드가 비치지 않게 바탕색을 칠한다.
class _PinnedTabs extends SliverPersistentHeaderDelegate {
  _PinnedTabs({required this.child});

  final Widget child;

  static const double _height = StubTabBar.height + 4;

  @override
  double get minExtent => _height;

  @override
  double get maxExtent => _height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) => ColoredBox(
    color: AppColors.canvas,
    child: Padding(padding: const EdgeInsets.fromLTRB(AppDimens.pageGutter, 0, AppDimens.pageGutter, 4), child: child),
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
        final groups = controller.groupsOf(tab);
        return CustomScrollView(
          key: PageStorageKey(tab),
          slivers: [
            SliverOverlapInjector(handle: NestedScrollView.sliverOverlapAbsorberHandleFor(context)),
            if (groups.isEmpty)
              SliverFillRemaining(hasScrollBody: false, child: _EmptyTab(tab: tab))
            else
              SliverPadding(
                // 맨 아래 카드가 하단 메뉴에 가리지 않게 띄운다 (떠 있는 유리 바일 때만 크게)
                padding: EdgeInsets.fromLTRB(
                  AppDimens.pageGutter,
                  0,
                  AppDimens.pageGutter,
                  AppBottomNav.contentInset,
                ),
                sliver: SliverList.list(
                  children: [
                    for (final (i, (title, items)) in groups.indexed)
                      Padding(
                        // 머리 없는 묶음은 탭 바로 아래에서 시작
                        padding: EdgeInsets.only(top: title == null && i == 0 ? 14 : 0),
                        child: GifticonGroupCard(
                          title: title,
                          items: items,
                          today: controller.today,
                          onTap: controller.openDetail,
                        ),
                      ),
                  ],
                ),
              ),
          ],
        );
      }),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.unread, required this.onBell, required this.onAdd});

  final bool unread;
  final VoidCallback onBell;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppDimens.textGutter, 8, AppDimens.pageGutter, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text.rich(
            TextSpan(
              children: [
                const TextSpan(text: '여기'),
                TextSpan(
                  text: '콘',
                  style: AppTextStyles.logo.copyWith(color: AppColors.brand),
                ),
              ],
            ),
            style: AppTextStyles.logo,
          ),
          const Spacer(),
          IconButton(
            onPressed: onBell,
            tooltip: unread ? '새 알림' : '알림',
            icon: Badge(
              isLabelVisible: unread,
              smallSize: 8,
              backgroundColor: AppColors.urgent,
              child: const Icon(CupertinoIcons.bell, size: AppDimens.iconSize, color: AppColors.primary),
            ),
          ),
          const Width(2),
          // 기프티콘 추가: 남색 동그라미 안 흰 + (시안 v6 B)
          IconButton.filled(
            onPressed: onAdd,
            tooltip: '기프티콘 추가',
            style: IconButton.styleFrom(
              backgroundColor: AppColors.primary,
              fixedSize: const Size.square(38),
              minimumSize: const Size.square(38),
              padding: EdgeInsets.zero,
            ),
            icon: const Icon(Icons.add_rounded, size: 22, color: AppColors.paper),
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
    final text = count == 0
        ? const TextSpan(text: '이번 주에 사라지는\n기프티콘이 없어요')
        : TextSpan(
            children: [
              const TextSpan(text: '이번 주에 '),
              TextSpan(
                text: '$count개',
                style: AppTextStyles.display.copyWith(color: AppColors.urgent),
              ),
              const TextSpan(text: '가\n사라져요'),
            ],
          );
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppDimens.textGutter, 6, AppDimens.textGutter, 0),
      child: Text.rich(text, style: AppTextStyles.display),
    );
  }
}

class _EmptyTab extends StatelessWidget {
  const _EmptyTab({required this.tab});

  final GifticonTab tab;

  @override
  Widget build(BuildContext context) {
    final (icon, title, description) = switch (tab) {
      GifticonTab.all => (Icons.confirmation_number_outlined, '아직 등록한 기프티콘이 없어요', '받은 기프티콘 이미지를 추가해 보세요'),
      GifticonTab.available => (Icons.confirmation_number_outlined, '사용 가능한 기프티콘이 없어요', '받은 기프티콘 이미지를 추가해 보세요'),
      GifticonTab.used => (Icons.check_circle_outline_rounded, '사용한 기프티콘이 없어요', null),
      GifticonTab.expired => (Icons.event_busy_rounded, '만료된 기프티콘이 없어요', null),
    };
    return EmptyView(icon: icon, title: title, description: description);
  }
}
