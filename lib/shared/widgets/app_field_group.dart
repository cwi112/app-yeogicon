import 'package:yeogicon/core/theme/app_colors.dart';
import 'package:yeogicon/core/theme/app_dimens.dart';
import 'package:yeogicon/core/theme/app_text_styles.dart';
import 'package:yeogicon/core/ui.dart';
import 'package:yeogicon/shared/widgets/app_card.dart';

/// 입력칸 여러 줄을 흰 카드 하나에 묶고 줄 사이에 구분선을 넣는다.
class AppFieldGroup extends StatelessWidget {
  const AppFieldGroup({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const Divider(height: 1, thickness: 1, color: AppColors.line),
            children[i],
          ],
        ],
      ),
    );
  }
}

/// 한 줄 입력칸: 왼쪽 이름표 | 가운데 값 | 오른쪽 아이콘. 세 요소 모두 세로 가운데 정렬
///
/// [controller]를 주면 글자 입력칸, [onTap]을 주면 누르는 칸(날짜 선택 등)이 된다.
class AppFieldRow extends StatelessWidget {
  const AppFieldRow({
    super.key,
    required this.label,
    this.controller,
    this.hint,
    this.value,
    this.onTap,
    this.keyboardType,
    this.trailingIcon = Icons.edit_outlined,
    this.highlight,
  }) : assert(controller != null || onTap != null);

  final String label;
  final TextEditingController? controller;
  final String? hint;

  /// 누르는 칸에 보여 줄 값. 없으면 [hint]를 회색으로 보여 준다.
  final String? value;
  final VoidCallback? onTap;
  final TextInputType? keyboardType;
  final IconData trailingIcon;

  /// 확인이 필요한 칸이면 값과 아이콘을 이 색으로 강조한다.
  final Color? highlight;

  static const double _height = 52;
  static const double _labelWidth = 76;

  @override
  Widget build(BuildContext context) {
    final valueStyle = AppTextStyles.bodyStrong.copyWith(color: highlight ?? AppColors.primary);
    final hintStyle = AppTextStyles.body.copyWith(color: AppColors.placeholder);
    final field = controller;

    final Widget content = field != null
        ? TextField(
            controller: field,
            keyboardType: keyboardType,
            style: valueStyle,
            textAlignVertical: TextAlignVertical.center,
            decoration: InputDecoration.collapsed(hintText: hint, hintStyle: hintStyle),
          )
        : Text(value ?? hint ?? '', style: value == null ? hintStyle : valueStyle);

    return InkWell(
      onTap: onTap,
      child: SizedBox(
        height: _height,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(width: _labelWidth, child: Text(label, style: AppTextStyles.label.copyWith(color: AppColors.muted))),
            Expanded(child: content),
            Icon(trailingIcon, size: AppDimens.iconSizeSmall, color: highlight ?? AppColors.muted),
          ],
        ),
      ),
    );
  }
}
