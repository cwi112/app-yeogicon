import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:getx_starter_kit/getx_starter_kit.dart';
import 'package:yeogicon/core/theme/app_colors.dart';
import 'package:yeogicon/core/theme/app_dimens.dart';
import 'package:yeogicon/core/theme/app_text_styles.dart';
import 'package:yeogicon/core/ui.dart';
import 'package:yeogicon/core/utils/date_text.dart';
import 'package:yeogicon/features/gifticon/presentation/add/barcode_input_formatter.dart';
import 'package:yeogicon/features/gifticon/presentation/add/gifticon_add_view_model.dart';
import 'package:yeogicon/features/gifticon/presentation/widgets/expiry_date_sheet.dart';
import 'package:yeogicon/shared/widgets/app_button.dart';
import 'package:yeogicon/shared/widgets/app_field_group.dart';
import 'package:yeogicon/shared/widgets/app_top_bar.dart';
import 'package:yeogicon/shared/widgets/dashed_border_box.dart';

/// 기프티콘 추가·수정. 수정은 저장된 값이 채워진 네 칸만 보여 주고, 오른쪽 위에 삭제가 있다.
///
/// 추가: 점선 칸(이미지 고르기, 다음 단계) → 직접 입력 네 칸 → 저장
class GifticonAddView extends BaseView<GifticonAddViewModel> {
  const GifticonAddView({super.key});

  @override
  PreferredSizeWidget? appBar(BuildContext context) => AppTopBar.close(
    onClose: Get.back,
    actions: [
      if (controller.isEditing) AppTopBarTextAction(label: '삭제', color: AppColors.urgent, onPressed: controller.delete),
    ],
  );

  @override
  Color? pageColor(BuildContext context) => AppColors.canvas;

  @override
  Widget body(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(2, 4, 2, 14),
            child: Text(controller.isEditing ? '기프티콘 수정' : '기프티콘 추가', style: AppTextStyles.headline),
          ),
          if (!controller.isEditing) ...[
            _ImagePicker(onTap: controller.pickImage),
            Padding(
              padding: const EdgeInsets.fromLTRB(2, 22, 2, 10),
              child: Text('직접 입력', style: AppTextStyles.groupTitle),
            ),
          ],
          Obx(
            () => AppFieldGroup(
              children: [
                AppFieldRow(
                  label: '교환처',
                  controller: controller.shop,
                  focusNode: controller.shopFocus,
                  hint: '스타벅스',
                  inputFormatters: [LengthLimitingTextInputFormatter(GifticonAddViewModel.shopMaxLength)],
                  error: _errorOf(AddField.shop),
                  footer: controller.suggestions.isEmpty
                      ? null
                      : _Suggestions(names: controller.suggestions.toList(), onTap: controller.pickSuggestion),
                ),
                AppFieldRow(
                  label: '상품명 (선택)',
                  controller: controller.name,
                  focusNode: controller.nameFocus,
                  hint: '카페 아메리카노 T',
                  inputFormatters: [LengthLimitingTextInputFormatter(GifticonAddViewModel.nameMaxLength)],
                ),
                AppFieldRow(
                  label: '유효기간',
                  hint: '마지막 날 고르기',
                  value: controller.expiresAt.value == null ? null : DateText.full(controller.expiresAt.value!),
                  trailingIcon: Icons.calendar_today_outlined,
                  onTap: _pickDate,
                  error: _errorOf(AddField.expiry),
                ),
                AppFieldRow(
                  label: '바코드 번호',
                  controller: controller.barcode,
                  focusNode: controller.barcodeFocus,
                  hint: '숫자만 입력',
                  keyboardType: TextInputType.number,
                  inputFormatters: [BarcodeInputFormatter()],
                  error: _errorOf(AddField.barcode),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String? _errorOf(AddField field) => controller.invalid.contains(field) ? field.emptyMessage : null;

  Future<void> _pickDate() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final picked = await ExpiryDateSheet.show(today: controller.today, initial: controller.expiresAt.value);
    controller.setExpiry(picked);
  }

  @override
  Widget? bottomNavigationBar(BuildContext context) => SafeArea(
    top: false,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      child: Obx(
        () => AppButton(
          label: controller.isEditing ? '고친 내용 저장' : '저장',
          dimmed: !controller.canSave.value,
          onPressed: controller.save,
        ),
      ),
    ),
  );
}

/// 교환처 칸 아래 추천 브랜드 단추. 한 줄로 두고 넘치면 옆으로 민다
class _Suggestions extends StatelessWidget {
  const _Suggestions({required this.names, required this.onTap});

  final List<String> names;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (final name in names)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Material(
                  color: AppColors.brandSoft,
                  borderRadius: BorderRadius.circular(18),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () => onTap(name),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                      child: Text(name, style: AppTextStyles.label.copyWith(fontWeight: FontWeight.w600)),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// 이미지 고르는 점선 칸. 아이콘과 글자는 가운데 정렬
class _ImagePicker extends StatelessWidget {
  const _ImagePicker({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '갤러리에서 기프티콘 이미지 고르기',
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: DashedBorderBox(
          color: AppColors.perforation,
          background: AppColors.paper,
          radius: AppDimens.radiusTicket + 2,
          child: SizedBox(
            height: 168,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 52,
                  height: 52,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: AppColors.brandSoft, borderRadius: BorderRadius.circular(16)),
                  child: const Icon(Icons.add_photo_alternate_outlined, size: 26, color: AppColors.brand),
                ),
                const Height(10),
                Text(
                  '갤러리에서 이미지 고르기',
                  style: AppTextStyles.bodyStrong.copyWith(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const Height(2),
                Text('교환처, 상품명, 유효기간, 바코드를 읽어 와요', style: AppTextStyles.label.copyWith(color: AppColors.muted)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
