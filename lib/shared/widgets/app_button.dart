import 'package:getx_starter_kit/getx_starter_kit.dart';
import 'package:yeogicon/core/theme/app_colors.dart';
import 'package:yeogicon/core/theme/app_dimens.dart';
import 'package:yeogicon/core/theme/app_text_styles.dart';
import 'package:yeogicon/core/ui.dart';

enum AppButtonTone {
  /// 짙은 남색 바탕, 흰 글자. 화면의 주요 동작 하나
  primary,

  /// 흰 바탕, 남색 글자. 회색 화면 위의 보조 동작
  surface,

  /// 연회색 바탕, 남색 글자. 흰 카드·창 안의 보조 동작
  secondary,

  /// 흰 바탕, [AppButton.accent] 색 글자. 브랜드 색 화면(바코드)의 주요 동작
  onColor,

  /// 반투명 흰 바탕, 흰 글자. 브랜드 색 화면의 보조 동작
  onColorGhost,
}

/// 앱 공통 버튼. 높이 54, 아이콘과 글자는 가로·세로 가운데 정렬
///
/// [label]이 없으면 아이콘만 있는 정사각형 버튼이 된다. 이때 [semanticLabel]로 기능을 알린다.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.onPressed,
    this.label,
    this.icon,
    this.tone = AppButtonTone.primary,
    this.semanticLabel,
    this.accent = AppColors.primary,
    this.dimmed = false,
  }) : assert(label != null || icon != null);

  final VoidCallback onPressed;
  final String? label;
  final IconData? icon;
  final AppButtonTone tone;
  final String? semanticLabel;

  /// onColor 톤의 글자색 (화면 바탕색과 같게)
  final Color accent;

  /// 아직 할 수 없는 상태를 흐리게 보여 준다. 누를 수는 있다 (눌러서 무엇이 빠졌는지 알려 줄 때)
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = switch (tone) {
      AppButtonTone.primary => (AppColors.primary, AppColors.paper),
      AppButtonTone.surface => (AppColors.paper, AppColors.primary),
      AppButtonTone.secondary => (AppColors.canvas, AppColors.primary),
      AppButtonTone.onColor => (AppColors.paper, accent),
      AppButtonTone.onColorGhost => (AppColors.paper.withValues(alpha: 0.16), AppColors.paper),
    };
    final radius = BorderRadius.circular(AppDimens.radiusButton);
    final text = label;

    return Semantics(
      button: true,
      label: semanticLabel,
      child: SizedBox(
        height: AppDimens.buttonHeight,
        width: text == null ? AppDimens.buttonHeight : null,
        child: Material(
          color: dimmed ? background.withValues(alpha: 0.4) : background,
          borderRadius: radius,
          child: InkWell(
            borderRadius: radius,
            onTap: onPressed,
            child: Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  if (icon != null) Icon(icon, size: text == null ? AppDimens.iconSize : 20, color: foreground),
                  if (icon != null && text != null) const Width(6),
                  if (text != null)
                    Text(
                      text,
                      style: AppTextStyles.button.copyWith(color: foreground),
                      textAlign: TextAlign.center,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
