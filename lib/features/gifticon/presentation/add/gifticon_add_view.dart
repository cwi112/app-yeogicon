import 'package:get/get.dart';
import 'package:getx_starter_kit/getx_starter_kit.dart';
import 'package:yeogicon/core/theme/app_colors.dart';
import 'package:yeogicon/core/theme/app_dimens.dart';
import 'package:yeogicon/core/theme/app_text_styles.dart';
import 'package:yeogicon/core/ui.dart';
import 'package:yeogicon/core/utils/date_text.dart';
import 'package:yeogicon/features/gifticon/presentation/add/gifticon_add_view_model.dart';
import 'package:yeogicon/shared/widgets/app_button.dart';
import 'package:yeogicon/shared/widgets/app_card.dart';
import 'package:yeogicon/shared/widgets/app_field_group.dart';
import 'package:yeogicon/shared/widgets/app_top_bar.dart';

/// 기프티콘 추가: 이미지 고르기(다음 단계) + 네 칸 입력 + 저장
class GifticonAddView extends BaseView<GifticonAddViewModel> {
  const GifticonAddView({super.key});

  @override
  PreferredSizeWidget? appBar(BuildContext context) => AppTopBar.close(onClose: Get.back);

  @override
  Color? pageColor(BuildContext context) => AppColors.canvas;

  @override
  Widget body(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(AppDimens.pageGutter, 0, AppDimens.pageGutter, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 4, 4, 14),
            child: Text('기프티콘 추가', style: AppTextStyles.headline),
          ),
          _ImagePicker(onTap: controller.pickImage),
          const Height(16),
          Obx(
            () => AppFieldGroup(
              children: [
                AppFieldRow(label: '상품명', controller: controller.name, hint: '카페 아메리카노 T'),
                AppFieldRow(label: '교환처', controller: controller.shop, hint: '스타벅스'),
                AppFieldRow(
                  label: '유효기간',
                  hint: '날짜 고르기',
                  value: controller.expiresAt.value == null ? null : DateText.yearMonthDay(controller.expiresAt.value!),
                  trailingIcon: Icons.calendar_today_outlined,
                  onTap: () => _pickDate(context),
                ),
                AppFieldRow(
                  label: '바코드',
                  controller: controller.barcode,
                  hint: '숫자만 입력',
                  keyboardType: TextInputType.number,
                ),
              ],
            ),
          ),
          Obx(() {
            final message = controller.error.value;
            if (message.isEmpty) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.fromLTRB(4, 10, 4, 0),
              // 문구가 두 줄이 되어도 아이콘은 첫 줄 가운데에 맞춘다 (13px × 줄높이 1.4 ≈ 18 → 위 1px)
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 1),
                    child: Icon(Icons.error_outline_rounded, size: 16, color: AppColors.urgent),
                  ),
                  const Width(6),
                  Expanded(child: Text(message, style: AppTextStyles.label.copyWith(color: AppColors.urgent))),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Future<void> _pickDate(BuildContext context) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final today = controller.today;
    final picked = await showDatePicker(
      context: context,
      initialDate: controller.expiresAt.value ?? today,
      firstDate: today.subtract(const Duration(days: 365)),
      lastDate: today.add(const Duration(days: 365 * 5)),
      helpText: '유효기간 마지막 날',
    );
    controller.setExpiry(picked);
  }

  @override
  Widget? bottomNavigationBar(BuildContext context) => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppDimens.pageGutter, 8, AppDimens.pageGutter, 16),
          child: AppButton(label: '저장', onPressed: controller.save),
        ),
      );
}

class _ImagePicker extends StatelessWidget {
  const _ImagePicker({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: AppColors.brandSoft, borderRadius: BorderRadius.circular(14)),
            child: const Icon(Icons.add_photo_alternate_outlined, size: AppDimens.iconSize, color: AppColors.brand),
          ),
          const Width(14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('기프티콘 이미지 고르기', style: AppTextStyles.bodyStrong),
                Text('상품명, 유효기간, 바코드를 읽어 와요', style: AppTextStyles.caption),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, size: AppDimens.iconSize, color: AppColors.muted),
        ],
      ),
    );
  }
}
