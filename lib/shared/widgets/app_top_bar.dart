import 'package:yeogicon/core/theme/app_colors.dart';
import 'package:yeogicon/core/theme/app_dimens.dart';
import 'package:yeogicon/core/theme/app_text_styles.dart';
import 'package:yeogicon/core/ui.dart';

/// 화면 위쪽 바: 왼쪽 아이콘 버튼(뒤로·닫기)과 오른쪽 동작들. 제목은 본문에 크게 둔다.
class AppTopBar extends StatelessWidget implements PreferredSizeWidget {
  const AppTopBar({
    super.key,
    required this.leadingIcon,
    required this.onLeading,
    required this.leadingLabel,
    this.actions = const [],
    this.color = AppColors.primary,
  });

  /// 뒤로 가기 버튼. 색 바탕 화면에서는 [color]를 흰색으로
  factory AppTopBar.back({
    Key? key,
    required VoidCallback onBack,
    Color color = AppColors.primary,
    List<Widget> actions = const [],
  }) => AppTopBar(
    key: key,
    leadingIcon: Icons.chevron_left_rounded,
    onLeading: onBack,
    leadingLabel: '뒤로',
    color: color,
    actions: actions,
  );

  /// 닫기 버튼
  factory AppTopBar.close({Key? key, required VoidCallback onClose, List<Widget> actions = const []}) =>
      AppTopBar(key: key, leadingIcon: Icons.close_rounded, onLeading: onClose, leadingLabel: '닫기', actions: actions);

  final IconData leadingIcon;
  final VoidCallback onLeading;
  final String leadingLabel;
  final List<Widget> actions;
  final Color color;

  static const double height = 52;

  @override
  Size get preferredSize => const Size.fromHeight(height);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: SizedBox(
        height: height,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              IconButton(
                onPressed: onLeading,
                tooltip: leadingLabel,
                icon: Icon(leadingIcon, size: 28, color: color),
              ),
              const Spacer(),
              ...actions,
            ],
          ),
        ),
      ),
    );
  }
}

/// [AppTopBar] 오른쪽에 넣는 아이콘 버튼
class AppTopBarAction extends StatelessWidget {
  const AppTopBarAction({super.key, required this.icon, required this.label, required this.onPressed});

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
    onPressed: onPressed,
    tooltip: label,
    icon: Icon(icon, size: AppDimens.iconSize, color: AppColors.primary),
  );
}

/// [AppTopBar] 오른쪽에 넣는 글자 버튼 (수정·삭제)
class AppTopBarTextAction extends StatelessWidget {
  const AppTopBarTextAction({super.key, required this.label, required this.onPressed, this.color = AppColors.primary});

  final String label;
  final VoidCallback onPressed;
  final Color color;

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: onPressed,
    style: TextButton.styleFrom(foregroundColor: color, minimumSize: const Size(56, 48)),
    child: Text(
      label,
      style: AppTextStyles.bodyStrong.copyWith(color: color, fontWeight: FontWeight.w600),
    ),
  );
}
