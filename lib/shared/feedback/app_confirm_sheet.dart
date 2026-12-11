import 'package:get/get.dart';
import 'package:getx_starter_kit/getx_starter_kit.dart';
import 'package:yeogicon/core/theme/app_colors.dart';
import 'package:yeogicon/core/theme/app_text_styles.dart';
import 'package:yeogicon/core/ui.dart';
import 'package:yeogicon/shared/widgets/app_button.dart';

/// 아래에서 올라오는 예/아니요 확인 창. ViewModel에서 context 없이 부를 수 있다.
///
/// 결과: 오른쪽(주요) 버튼 true, 왼쪽 버튼 false, 아래로 밀어 닫으면 null
/// [header]를 주면 질문 위에 무엇에 대한 질문인지 보여 준다 (예: 기프티콘 작은 카드)
abstract final class AppConfirmSheet {
  static Future<bool?> show({
    required String title,
    Widget? header,
    String? caption,
    String? description,
    required String confirmLabel,
    required String cancelLabel,
  }) {
    return Get.bottomSheet<bool>(
      _ConfirmSheet(
        title: title,
        header: header,
        caption: caption,
        description: description,
        confirmLabel: confirmLabel,
        cancelLabel: cancelLabel,
      ),
      backgroundColor: AppColors.paper,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
      isScrollControlled: true,
    );
  }
}

class _ConfirmSheet extends StatelessWidget {
  const _ConfirmSheet({
    required this.title,
    required this.header,
    required this.caption,
    required this.description,
    required this.confirmLabel,
    required this.cancelLabel,
  });

  final String title;
  final Widget? header;
  final String? caption;
  final String? description;
  final String confirmLabel;
  final String cancelLabel;

  @override
  Widget build(BuildContext context) {
    final top = caption;
    final body = description;
    final head = header;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 밀어서 닫을 수 있다는 손잡이
            Center(
              child: Container(
                width: 38,
                height: 5,
                decoration: BoxDecoration(color: AppColors.line, borderRadius: BorderRadius.circular(2)),
              ),
            ),
            const Height(22),
            if (head != null) ...[head, const Height(22)],
            if (top != null) Text(top, style: AppTextStyles.label.copyWith(color: AppColors.muted)),
            Text(title, style: AppTextStyles.sheetTitle),
            if (body != null) ...[
              const Height(8),
              Text(body, style: AppTextStyles.body.copyWith(color: AppColors.ink2, height: 1.55)),
            ],
            const Height(26),
            Row(
              children: [
                Expanded(
                  flex: 10,
                  child: AppButton(
                    label: cancelLabel,
                    tone: AppButtonTone.secondary,
                    onPressed: () => Get.back(result: false),
                  ),
                ),
                const Width(10),
                // 주요 버튼을 조금 더 넓게
                Expanded(
                  flex: 14,
                  child: AppButton(label: confirmLabel, onPressed: () => Get.back(result: true)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
