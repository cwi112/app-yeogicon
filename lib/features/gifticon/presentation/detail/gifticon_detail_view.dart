import 'dart:io';

import 'package:barcode_widget/barcode_widget.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:getx_starter_kit/getx_starter_kit.dart';
import 'package:yeogicon/core/theme/app_colors.dart';
import 'package:yeogicon/core/theme/app_dimens.dart';
import 'package:yeogicon/core/theme/app_text_styles.dart';
import 'package:yeogicon/core/ui.dart';
import 'package:yeogicon/core/utils/date_text.dart';
import 'package:yeogicon/features/gifticon/data/models/gifticon.dart';
import 'package:yeogicon/features/gifticon/data/scan/barcode_drawing.dart';
import 'package:yeogicon/features/gifticon/presentation/detail/gifticon_detail_view_model.dart';
import 'package:yeogicon/features/gifticon/presentation/widgets/expiry_style.dart';
import 'package:yeogicon/features/gifticon/presentation/widgets/original_image.dart';
import 'package:yeogicon/features/gifticon/presentation/widgets/remaining_text.dart';
import 'package:yeogicon/features/gifticon/presentation/widgets/shop_logo.dart';
import 'package:yeogicon/shared/widgets/app_button.dart';
import 'package:yeogicon/shared/widgets/app_segment.dart';
import 'package:yeogicon/shared/widgets/app_top_bar.dart';
import 'package:yeogicon/shared/widgets/coupon_shape.dart';
import 'package:yeogicon/shared/widgets/empty_view.dart';
import 'package:yeogicon/shared/widgets/privacy_cover.dart';

/// 바코드 보기: 바탕은 기프티콘 종류 색, 그 위에 흰 쿠폰 한 장. 절취선 위는 남은 날, 아래는 바코드
///
/// 사용함·만료된 기프티콘은 바탕을 회색 남색으로 가라앉힌다.
class GifticonDetailView extends BaseView<GifticonDetailViewModel> {
  const GifticonDetailView({super.key});

  /// 화면 바탕색: 쓸 수 있으면 종류 색, 아니면 가라앉은 남색
  Color _background() {
    final g = controller.gifticon;
    if (g == null) return AppColors.canvas;
    return g.isUsable(controller.today) ? ShopLogo.colorOf(g.category) : AppColors.ink2;
  }

  /// 뒤로 가기는 막지 않는다 (아이폰 밀어서 뒤로 가기가 되게). 닫힌 뒤 ViewModel이 사용 여부를 묻는다.
  @override
  Widget build(BuildContext context) => PopScope(
    onPopInvokedWithResult: (didPop, _) {
      if (didPop) controller.onPopped();
    },
    // 색 바탕이라 위쪽 상태 표시줄(시간·배터리) 아이콘을 밝게
    child: AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(statusBarColor: Colors.transparent),
      // 최근 앱 화면에 바코드가 찍히지 않게 가린다 (이 화면에서만)
      child: PrivacyCover(
        child: Obx(() => ColoredBox(color: _background(), child: super.build(context))),
      ),
    ),
  );

  @override
  PreferredSizeWidget? appBar(BuildContext context) => AppTopBar.back(
    onBack: controller.onBack,
    color: AppColors.paper,
    actions: [AppTopBarTextAction(label: '수정', color: AppColors.paper, onPressed: controller.openEdit)],
  );

  @override
  Color? pageColor(BuildContext context) => Colors.transparent;

  @override
  Widget body(BuildContext context) {
    return Obx(() {
      final g = controller.gifticon;
      if (g == null) {
        return const EmptyView(icon: Icons.search_off_rounded, title: '기프티콘을 찾을 수 없어요');
      }
      final image = controller.image;
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 6, 20, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (image != null) ...[
              AppSegment(
                labels: const ['바코드', '원본'],
                index: controller.showOriginal.value ? 1 : 0,
                onSelect: (i) => controller.showOriginal.value = i == 1,
              ),
              const Height(12),
            ],
            if (image != null && controller.showOriginal.value)
              _OriginalCard(file: image)
            else
              CouponShape(
                direction: Axis.vertical,
                radius: 28,
                notchRadius: AppDimens.notchLarge,
                first: _TicketTop(gifticon: g, today: controller.today),
                second: _TicketBarcode(
                  gifticon: g,
                  brightened: controller.brightened.value,
                  image: image,
                  originalBox: controller.barcodeBox.value,
                  onCopy: controller.copyNumber,
                ),
              ),
            const Height(14),
            _WhereCard(shop: g.shop, onTap: controller.openNearby),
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
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: Obx(() {
          final g = controller.gifticon;
          if (g == null) return const SizedBox.shrink();
          final (String label, VoidCallback action)? main = g.isUsed
              ? ('다시 사용 가능으로 옮기기', controller.undoUsed)
              : g.isUsable(controller.today)
              ? ('사용했어요', controller.markUsed)
              : null;
          if (main == null) return const SizedBox.shrink();
          return AppButton(label: main.$1, tone: AppButtonTone.onColor, accent: _background(), onPressed: main.$2);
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
    // 남은 날 숫자 색: 여유 있을 때 회색 대신 앱 남색으로 또렷하게
    final color = style == ExpiryStyle.relaxed ? AppColors.primary : style.color;

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ShopLogo(category: gifticon.category, shop: gifticon.shop, size: 32),
              const Width(10),
              Expanded(
                child: Text(
                  gifticon.shop,
                  style: AppTextStyles.label.copyWith(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.ink2),
                ),
              ),
            ],
          ),
          const Height(12),
          Text(gifticon.name, style: AppTextStyles.ticketTitle),
          const Height(16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              if (big.isNotEmpty) ...[
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(big, style: AppTextStyles.hugeNumber.copyWith(color: color)),
                  ),
                ),
                const Width(10),
              ],
              Text(
                small,
                style: AppTextStyles.bodyStrong.copyWith(fontWeight: FontWeight.w700, color: color),
              ),
            ],
          ),
          const Height(8),
          Text(
            '${DateText.full(gifticon.expiresAt)}까지$exactDays',
            style: AppTextStyles.label.copyWith(color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}

class _TicketBarcode extends StatelessWidget {
  const _TicketBarcode({
    required this.gifticon,
    required this.brightened,
    required this.image,
    required this.originalBox,
    required this.onCopy,
  });

  final Gifticon gifticon;
  final bool brightened;
  final File? image;

  /// 다시 그린 것을 믿을 수 없을 때 대신 보여 줄 원본의 바코드 자리
  final Rect? originalBox;

  /// 번호 복사 (바코드 없이 번호만 있는 쿠폰)
  final VoidCallback onCopy;

  Widget _barcode() {
    final file = image;
    final box = originalBox;
    if (file != null && box != null) {
      return SizedBox(
        height: 160,
        width: double.infinity,
        child: OriginalImage(file: file, focus: box, tight: true),
      );
    }
    final format = gifticon.barcodeFormat;
    final barcode = BarcodeDrawing.of(format);
    if (barcode == null) return const SizedBox.shrink();
    final square = BarcodeDrawing.isSquare(format);
    return BarcodeWidget(
      barcode: barcode,
      data: gifticon.barcode,
      width: square ? 200 : null,
      height: square ? 200 : 108,
      drawText: false,
      color: AppColors.primary,
      errorBuilder: (_, _) => Text('바코드를 그릴 수 없어요', style: AppTextStyles.caption),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
      child: Column(
        children: [
          if (gifticon.barcodeFormat == BarcodeFormat.none) ...[
            Text(
              gifticon.barcodeText,
              style: AppTextStyles.barcodeNumber.copyWith(fontSize: 26, height: 1.4),
              textAlign: TextAlign.center,
            ),
            TextButton(
              onPressed: onCopy,
              child: Text('번호 복사', style: AppTextStyles.label.copyWith(color: AppColors.ink2)),
            ),
          ] else ...[
            _barcode(),
            const Height(12),
            Text(gifticon.barcodeText, style: AppTextStyles.barcodeNumber, textAlign: TextAlign.center),
          ],
          if (brightened) ...[
            const Height(10),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.light_mode_outlined, size: 16, color: AppColors.muted),
                const Width(6),
                Text('밝기를 최대로 올렸어요', style: AppTextStyles.caption),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// "원본"을 골랐을 때: 등록할 때 고른 이미지. 누르면 화면 가득 크게 본다
class _OriginalCard extends StatelessWidget {
  const _OriginalCard({required this.file});

  final File file;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: '원본 이미지 크게 보기',
    child: GestureDetector(
      onTap: () => OriginalImageViewer.show(file),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: ColoredBox(
          color: AppColors.paper,
          child: SizedBox(
            height: MediaQuery.sizeOf(context).height * 0.56,
            child: OriginalImage(file: file),
          ),
        ),
      ),
    ),
  );
}

/// 근처 매장: 색 바탕 위 반투명 흰 띠
class _WhereCard extends StatelessWidget {
  const _WhereCard({required this.shop, required this.onTap});

  final String shop;

  /// 주변 매장 지도로 가기
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.paper.withValues(alpha: 0.14),
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          child: Row(
            children: [
              const Icon(Icons.place_outlined, size: 22, color: AppColors.paper),
              const Width(12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '근처 매장',
                      style: AppTextStyles.bodyStrong.copyWith(fontWeight: FontWeight.w700, color: AppColors.paper),
                    ),
                    Text(
                      '근처 $shop 매장을 지도에서 보기',
                      style: AppTextStyles.label.copyWith(color: AppColors.paper.withValues(alpha: 0.75)),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, size: 24, color: AppColors.paper),
            ],
          ),
        ),
      ),
    );
  }
}
