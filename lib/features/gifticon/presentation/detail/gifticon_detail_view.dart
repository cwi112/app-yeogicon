import 'package:barcode_widget/barcode_widget.dart';
import 'package:get/get.dart';
import 'package:getx_starter_kit/getx_starter_kit.dart';
import 'package:yeogicon/core/theme/app_colors.dart';
import 'package:yeogicon/core/theme/app_dimens.dart';
import 'package:yeogicon/core/theme/app_text_styles.dart';
import 'package:yeogicon/core/ui.dart';
import 'package:yeogicon/core/utils/date_text.dart';
import 'package:yeogicon/features/gifticon/data/models/gifticon.dart';
import 'package:yeogicon/features/gifticon/presentation/detail/gifticon_detail_view_model.dart';
import 'package:yeogicon/features/gifticon/presentation/widgets/expiry_style.dart';
import 'package:yeogicon/features/gifticon/presentation/widgets/remaining_text.dart';
import 'package:yeogicon/features/gifticon/presentation/widgets/shop_logo.dart';
import 'package:yeogicon/shared/widgets/app_button.dart';
import 'package:yeogicon/shared/widgets/app_card.dart';
import 'package:yeogicon/shared/widgets/app_top_bar.dart';
import 'package:yeogicon/shared/widgets/coupon_shape.dart';
import 'package:yeogicon/shared/widgets/empty_view.dart';

/// 바코드 보기: 화면 전체가 쿠폰 한 장. 절취선 위는 남은 날, 아래는 바코드
class GifticonDetailView extends BaseView<GifticonDetailViewModel> {
  const GifticonDetailView({super.key});

  /// 휴대폰 뒤로 가기·밀어서 뒤로 가기도 바로 나가지 않고 ViewModel의 onBack을 거친다 (사용 여부 묻기)
  @override
  Widget build(BuildContext context) => PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) controller.onBack();
        },
        child: super.build(context),
      );

  @override
  PreferredSizeWidget? appBar(BuildContext context) => AppTopBar.back(onBack: controller.onBack);

  @override
  Color? pageColor(BuildContext context) => AppColors.canvas;

  @override
  Widget body(BuildContext context) {
    return Obx(() {
      final g = controller.gifticon;
      if (g == null) {
        return const EmptyView(icon: Icons.search_off_rounded, title: '기프티콘을 찾을 수 없어요');
      }
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(AppDimens.pageGutter, 4, AppDimens.pageGutter, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CouponShape(
              direction: Axis.vertical,
              radius: AppDimens.radiusTicket,
              notchRadius: AppDimens.notchLarge,
              first: _TicketTop(gifticon: g, today: controller.today),
              second: _TicketBarcode(gifticon: g, brightened: controller.brightened.value),
            ),
            const Height(14),
            AppCard(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Icon(Icons.place_outlined, size: 22, color: AppColors.brand),
                  const Width(10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('쓸 수 있는 곳', style: AppTextStyles.body),
                        Text('${g.shop} 매장', style: AppTextStyles.caption),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }

  @override
  Widget? bottomNavigationBar(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppDimens.pageGutter, 8, AppDimens.pageGutter, 16),
        child: Obx(() {
          final g = controller.gifticon;
          if (g == null) return const SizedBox.shrink();
          final (String label, VoidCallback action)? main = g.isUsed
              ? ('다시 쓸 수 있음으로 옮기기', controller.undoUsed)
              : g.isUsable(controller.today)
                  ? ('사용했어요', controller.markUsed)
                  : null;
          return Row(
            children: [
              AppButton(
                icon: Icons.image_outlined,
                tone: AppButtonTone.surface,
                semanticLabel: '원본 이미지 보기',
                onPressed: controller.openImage,
              ),
              if (main != null) ...[
                const Width(8),
                Expanded(child: AppButton(label: main.$1, onPressed: main.$2)),
              ],
            ],
          );
        }),
      ),
    );
  }
}

class _TicketTop extends StatelessWidget {
  const _TicketTop({required this.gifticon, required this.today});

  final Gifticon gifticon;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final style = ExpiryStyle.of(gifticon, today);
    final days = gifticon.daysLeft(today);
    final (String big, String small) = switch (gifticon) {
      Gifticon(isUsed: true) => ('', '사용한 기프티콘이에요'),
      _ when days < 0 => ('${-days}일', '지났어요'),
      _ when days == 0 => ('오늘', '까지예요'),
      _ => (RemainingText.long(days), '남았어요'),
    };
    // 개월·년으로 줄여 쓴 경우 날짜 줄에 정확한 날 수를 덧붙인다
    final exactDays = days > 0 && !RemainingText.isDays(days) && !gifticon.isUsed ? ' ($days일)' : '';

    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 22, 22, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              ShopLogo(category: gifticon.category, size: 28),
              const Width(8),
              Expanded(child: Text(gifticon.shop, style: AppTextStyles.label.copyWith(color: AppColors.muted))),
            ],
          ),
          const Height(10),
          Text(gifticon.name, style: AppTextStyles.headline),
          const Height(14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              if (big.isNotEmpty) ...[
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(big, style: AppTextStyles.bigNumber.copyWith(color: style.color)),
                  ),
                ),
                const Width(8),
              ],
              Text(small, style: AppTextStyles.bodyStrong.copyWith(color: style.color)),
            ],
          ),
          const Height(6),
          Text('${DateText.full(gifticon.expiresAt)}까지$exactDays',
              style: AppTextStyles.label.copyWith(color: AppColors.muted)),
        ],
      ),
    );
  }
}

class _TicketBarcode extends StatelessWidget {
  const _TicketBarcode({required this.gifticon, required this.brightened});

  final Gifticon gifticon;
  final bool brightened;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 24, 22, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          BarcodeWidget(
            barcode: Barcode.code128(),
            data: gifticon.barcode,
            height: 96,
            drawText: false,
            color: AppColors.primary,
            errorBuilder: (_, _) => Text('바코드를 그릴 수 없어요', style: AppTextStyles.caption),
          ),
          const Height(12),
          Text(gifticon.barcodeText, style: AppTextStyles.barcodeNumber, textAlign: TextAlign.center),
          if (brightened) ...[
            const Height(10),
            Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Icon(Icons.light_mode_outlined, size: 16, color: AppColors.muted),
                const Width(4),
                Text('밝기를 최대로 올렸어요', style: AppTextStyles.caption),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
