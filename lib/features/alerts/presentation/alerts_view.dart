import 'package:get/get.dart';
import 'package:getx_starter_kit/getx_starter_kit.dart';
import 'package:yeogicon/core/theme/app_colors.dart';
import 'package:yeogicon/core/theme/app_dimens.dart';
import 'package:yeogicon/core/theme/app_text_styles.dart';
import 'package:yeogicon/core/ui.dart';
import 'package:yeogicon/features/alerts/data/alert_center.dart';
import 'package:yeogicon/features/alerts/presentation/alerts_view_model.dart';
import 'package:yeogicon/features/alerts/presentation/widgets/alert_status.dart';
import 'package:yeogicon/features/gifticon/presentation/widgets/shop_logo.dart';
import 'package:yeogicon/shared/widgets/app_field_group.dart';
import 'package:yeogicon/shared/widgets/app_top_bar.dart';
import 'package:yeogicon/shared/widgets/empty_view.dart';

/// 받은 알림 (시안 v10 4-A): 다음 알림 안내 → 날짜별로 받은 알림. 누르면 바코드 화면
class AlertsView extends BaseView<AlertsViewModel> {
  const AlertsView({super.key});

  @override
  PreferredSizeWidget? appBar(BuildContext context) => AppTopBar.back(
    onBack: () => Get.back<void>(),
    actions: [AppTopBarTextAction(label: '알림 설정', onPressed: controller.openSettings)],
  );

  @override
  Color? pageColor(BuildContext context) => AppColors.canvas;

  @override
  Widget body(BuildContext context) => Obx(() {
    final groups = controller.groups;
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(AppDimens.pageGutter, 0, AppDimens.pageGutter, 0),
          sliver: SliverList.list(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(2, 0, 2, 14),
                child: Text('알림', style: AppTextStyles.headline),
              ),
              if (controller.center.allowed.value) const NextAlertBanner() else const AlertBlockedCard(),
            ],
          ),
        ),
        if (groups.isEmpty)
          const SliverFillRemaining(
            hasScrollBody: false,
            child: EmptyView(icon: CupertinoIcons.bell, title: '받은 알림이 없어요', description: '유효기간이 끝나기 전에 온 알림이 여기에 모여요'),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(AppDimens.pageGutter, 0, AppDimens.pageGutter, 24),
            sliver: SliverList.list(
              children: [
                for (final (title, items) in groups) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(2, 22, 2, 10),
                    child: Text(title, style: AppTextStyles.groupTitle),
                  ),
                  AppFieldGroup(
                    children: [
                      for (final r in items)
                        _Row(
                          alert: r,
                          fresh: controller.isFresh(r),
                          usable: r.gifticon.isUsable(controller.today),
                          onTap: () => controller.openGifticon(r.gifticon),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
      ],
    );
  });
}

/// 한 줄: 로고 · 상품명 · 브랜드와 알린 내용 · 처음 보는 것이면 빨간 점. 이미 쓴 것은 흐리게
class _Row extends StatelessWidget {
  const _Row({required this.alert, required this.fresh, required this.usable, required this.onTap});

  final ReceivedAlert alert;
  final bool fresh;
  final bool usable;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final g = alert.gifticon;
    final state = g.isUsed
        ? '사용했어요'
        : !usable
        ? '기간이 지났어요'
        : switch (alert.daysLeft) {
            0 => '오늘까지예요',
            1 => '내일까지예요',
            final days => '$days일 남았어요',
          };
    return Semantics(
      button: true,
      label: '${g.shop} ${g.name}, $state${fresh ? ', 새 알림' : ''}',
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: Opacity(
          opacity: usable ? 1 : 0.45,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                ShopLogo(category: g.category, shop: g.shop),
                const Width(13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(g.name, style: AppTextStyles.itemTitle, maxLines: 1, overflow: TextOverflow.ellipsis),
                      const Height(1),
                      Text(
                        '${g.shop}, $state',
                        style: AppTextStyles.caption,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                if (fresh) ...[const Width(10), const AlertDot()],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 안 본 알림 표시
class AlertDot extends StatelessWidget {
  const AlertDot({super.key});

  @override
  Widget build(BuildContext context) => Container(
    width: 8,
    height: 8,
    decoration: const BoxDecoration(color: AppColors.urgent, shape: BoxShape.circle),
  );
}
