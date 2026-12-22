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
import 'package:yeogicon/features/gifticon/presentation/widgets/original_image.dart';
import 'package:yeogicon/shared/widgets/app_button.dart';
import 'package:yeogicon/shared/widgets/app_field_group.dart';
import 'package:yeogicon/shared/widgets/app_top_bar.dart';
import 'package:yeogicon/shared/widgets/dashed_border_box.dart';

/// 기프티콘 추가·수정. 수정은 저장된 값이 채워진 네 칸만 보여 주고, 오른쪽 위에 삭제가 있다.
///
/// 추가: 점선 칸(이미지 고르기) 또는 직접 입력 네 칸 → 저장
/// 이미지를 고르면 원본이 위에, 읽은 값이 채워진 칸이 아래에 온다. 같은 번호끼리 비교한다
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
  Widget body(BuildContext context) => Obx(() {
    final image = controller.image.value;
    if (controller.reading.value) return const _Reading();
    if (image == null) return _form(context);
    // 원본 위 · 값 아래: 원본은 위에 붙어 있고 칸만 스크롤한다
    return LayoutBuilder(
      builder: (context, box) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            // 키보드가 올라와 좁아지면 원본을 줄여 칸이 보이게 한다
            height: box.maxHeight < 480 ? box.maxHeight * 0.38 : box.maxHeight * 0.44,
            margin: const EdgeInsets.fromLTRB(20, 0, 20, 0),
            child: _Original(controller),
          ),
          Expanded(child: _form(context)),
        ],
      ),
    );
  });

  Widget _form(BuildContext context) {
    final hasImage = controller.image.value != null;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, hasImage ? 12 : 0, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!hasImage || controller.isEditing)
            Padding(
              padding: const EdgeInsets.fromLTRB(2, 4, 2, 14),
              child: Text(controller.isEditing ? '기프티콘 수정' : '기프티콘 추가', style: AppTextStyles.headline),
            )
          else
            Padding(
              padding: const EdgeInsets.fromLTRB(2, 0, 2, 10),
              child: Text('읽은 내용이 원본과 같은지 확인해 주세요', style: AppTextStyles.groupTitle),
            ),
          if (!hasImage && !controller.isEditing) ...[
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
                  number: _numberOf(FormSlot.shop),
                  note: controller.notes[FormSlot.shop],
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
                  number: _numberOf(FormSlot.name),
                  note: controller.notes[FormSlot.name],
                  controller: controller.name,
                  focusNode: controller.nameFocus,
                  hint: '카페 아메리카노 T',
                  inputFormatters: [LengthLimitingTextInputFormatter(GifticonAddViewModel.nameMaxLength)],
                ),
                AppFieldRow(
                  label: '유효기간',
                  number: _numberOf(FormSlot.expiry),
                  note: controller.notes[FormSlot.expiry],
                  hint: '마지막 날 고르기',
                  value: controller.expiresAt.value == null ? null : DateText.full(controller.expiresAt.value!),
                  trailingIcon: Icons.calendar_today_outlined,
                  onTap: _pickDate,
                  error: _errorOf(AddField.expiry),
                ),
                AppFieldRow(
                  label: '바코드 번호',
                  number: _numberOf(FormSlot.barcode),
                  note: controller.notes[FormSlot.barcode],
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

  /// 원본에서 찾은 칸만 번호를 붙인다
  int? _numberOf(FormSlot slot) => controller.marks.containsKey(slot) ? slot.number : null;

  String? _errorOf(AddField field) => controller.invalid.contains(field) ? field.emptyMessage : null;

  Future<void> _pickDate() async {
    FocusManager.instance.primaryFocus?.unfocus();
    controller.active.value = FormSlot.expiry;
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
          dimmed: !controller.canSave.value || controller.reading.value,
          onPressed: controller.save,
        ),
      ),
    ),
  );
}

/// 이미지를 읽는 동안 (보통 1~2초)
class _Reading extends StatelessWidget {
  const _Reading();

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(width: 32, height: 32, child: CircularProgressIndicator(strokeWidth: 3, color: AppColors.brand)),
        const Height(20),
        Text('기프티콘을 읽고 있어요', style: AppTextStyles.title),
        const Height(6),
        Text('이미지는 휴대폰 밖으로 나가지 않아요', style: AppTextStyles.label.copyWith(color: AppColors.muted)),
      ],
    ),
  );
}

/// 위에 붙어 있는 원본. 고치는 칸의 자리를 확대하고, 누르면 화면 가득 크게 본다
class _Original extends StatelessWidget {
  const _Original(this.controller);

  final GifticonAddViewModel controller;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(AppDimens.radiusTicket),
    child: ColoredBox(
      color: AppColors.well,
      child: Stack(
        children: [
          Positioned.fill(
            child: Semantics(
              button: true,
              label: '원본 이미지 크게 보기',
              child: GestureDetector(
                onTap: () {
                  final file = controller.image.value;
                  if (file != null) OriginalImageViewer.show(file);
                },
                child: Obx(() {
                  final file = controller.image.value;
                  final active = controller.active.value;
                  if (file == null) return const SizedBox.shrink();
                  return OriginalImage(
                    file: file,
                    focus: active == null ? null : controller.marks[active],
                    marks: [
                      for (final MapEntry(key: slot, value: box) in controller.marks.entries)
                        ImageMark(number: slot.number, box: box, needsCheck: controller.notes.containsKey(slot)),
                    ],
                  );
                }),
              ),
            ),
          ),
          if (!controller.isEditing)
            Positioned(
              right: 10,
              bottom: 10,
              child: Material(
                color: AppColors.primary.withValues(alpha: 0.82),
                borderRadius: BorderRadius.circular(18),
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: controller.pickImage,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                    child: Text(
                      '다른 이미지',
                      style: AppTextStyles.label.copyWith(color: AppColors.paper, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ),
            ),
        ],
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
