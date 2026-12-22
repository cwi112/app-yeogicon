import 'package:flutter/services.dart';
import 'package:yeogicon/core/theme/app_colors.dart';
import 'package:yeogicon/core/theme/app_dimens.dart';
import 'package:yeogicon/core/theme/app_shadows.dart';
import 'package:yeogicon/core/theme/app_text_styles.dart';
import 'package:yeogicon/core/ui.dart';

/// 입력칸 여러 줄을 흰 카드 하나에 묶고 줄 사이에 옅은 구분선을 넣는다.
class AppFieldGroup extends StatelessWidget {
  const AppFieldGroup({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppDimens.radiusTicket),
        boxShadow: AppShadows.card,
      ),
      child: Material(
        color: AppColors.paper,
        borderRadius: BorderRadius.circular(AppDimens.radiusTicket),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0) const Divider(height: 1, thickness: 1, color: AppColors.divider),
              children[i],
            ],
          ],
        ),
      ),
    );
  }
}

/// 한 칸: 위에 작은 이름표, 아래에 값. 오른쪽에 아이콘(선택)
///
/// [controller]를 주면 글자 입력칸, [onTap]을 주면 누르는 칸(날짜 고르기 등)이 된다.
/// 글자를 쓰고 있는 칸은 왼쪽 안쪽에 둥근 초록 막대가 생긴다.
class AppFieldRow extends StatefulWidget {
  const AppFieldRow({
    super.key,
    required this.label,
    this.controller,
    this.hint,
    this.value,
    this.onTap,
    this.keyboardType,
    this.trailingIcon,
    this.highlight,
    this.focusNode,
    this.inputFormatters,
    this.error,
    this.note,
    this.number,
    this.footer,
  }) : assert(controller != null || onTap != null);

  final String label;
  final TextEditingController? controller;
  final String? hint;

  /// 누르는 칸에 보여 줄 값. 없으면 [hint]를 옅은 회색으로 보여 준다.
  final String? value;
  final VoidCallback? onTap;
  final TextInputType? keyboardType;
  final IconData? trailingIcon;

  /// 확인이 필요한 칸이면 값과 아이콘을 이 색으로 강조한다.
  final Color? highlight;

  /// 화면 쪽에서 이 칸으로 커서를 옮겨야 할 때 준다. 준 쪽에서 정리(dispose)한다.
  final FocusNode? focusNode;
  final List<TextInputFormatter>? inputFormatters;

  /// 고쳐야 할 내용. 있으면 이름표가 빨개지고 값 아래에 문구가 나온다.
  final String? error;

  /// 한 번 더 확인해 달라는 노란 안내. [error]가 있으면 그것만 보여 준다
  final String? note;

  /// 이름표 앞의 번호 (원본 이미지 위 번호 상자와 짝)
  final int? number;

  /// 값 아래에 붙는 것 (추천 단추 등)
  final Widget? footer;

  @override
  State<AppFieldRow> createState() => _AppFieldRowState();
}

class _AppFieldRowState extends State<AppFieldRow> {
  late final FocusNode _focus = widget.focusNode ?? FocusNode();
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _focus.addListener(_onFocus);
  }

  void _onFocus() => setState(() => _focused = _focus.hasFocus);

  @override
  void dispose() {
    _focus.removeListener(_onFocus);
    if (widget.focusNode == null) _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final valueStyle = AppTextStyles.field.copyWith(color: widget.highlight ?? AppColors.primary);
    final hintStyle = AppTextStyles.field.copyWith(color: AppColors.placeholder, fontWeight: FontWeight.w500);
    final field = widget.controller;
    final icon = widget.trailingIcon;
    final error = widget.error;
    final note = widget.note;
    final number = widget.number;
    final footer = widget.footer;
    final accent = error != null ? AppColors.urgent : (_focused ? AppColors.brand : null);

    final Widget content = field != null
        ? TextField(
            controller: field,
            focusNode: _focus,
            keyboardType: widget.keyboardType,
            inputFormatters: widget.inputFormatters,
            style: valueStyle,
            decoration: InputDecoration.collapsed(hintText: widget.hint, hintStyle: hintStyle),
          )
        : Text(widget.value ?? widget.hint ?? '', style: widget.value == null ? hintStyle : valueStyle);

    return InkWell(
      onTap: widget.onTap ?? _focus.requestFocus,
      child: Stack(
        children: [
          // 쓰고 있는 칸 표시: 카드 둥근 모서리에 잘리지 않게 안쪽에 띄운 둥근 막대
          Positioned(
            left: 7,
            top: 14,
            bottom: 14,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              width: 3,
              decoration: BoxDecoration(color: accent ?? Colors.transparent, borderRadius: BorderRadius.circular(2)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 13, 18, 13),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          if (number != null) ...[
                            NumberBadge(
                              number,
                              color: error == null && note != null ? AppColors.soon : AppColors.brand,
                            ),
                            const SizedBox(width: 6),
                          ],
                          Text(
                            widget.label,
                            style: accent == null
                                ? AppTextStyles.fieldLabel
                                : AppTextStyles.fieldLabel.copyWith(color: accent),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      content,
                      if (error != null) ...[
                        const SizedBox(height: 4),
                        Text(error, style: AppTextStyles.label.copyWith(color: AppColors.urgent)),
                      ] else if (note != null) ...[
                        const SizedBox(height: 4),
                        Text(note, style: AppTextStyles.label.copyWith(color: AppColors.soon)),
                      ],
                      ?footer,
                    ],
                  ),
                ),
                if (icon != null) Icon(icon, size: 20, color: widget.highlight ?? AppColors.muted),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 동그란 번호표. 원본 이미지의 상자와 입력칸을 짝지을 때 쓴다
class NumberBadge extends StatelessWidget {
  const NumberBadge(this.number, {super.key, required this.color});

  final int number;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: 16,
    height: 16,
    alignment: Alignment.center,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    child: Text(
      '$number',
      style: AppTextStyles.tiny.copyWith(color: AppColors.paper, fontWeight: FontWeight.w700, fontSize: 10, height: 1),
      textScaler: TextScaler.noScaling,
    ),
  );
}
