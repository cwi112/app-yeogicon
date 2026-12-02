import 'package:yeogicon/core/theme/app_colors.dart';
import 'package:yeogicon/core/ui.dart';
import 'package:yeogicon/shared/widgets/app_button.dart';

/// 목록 위에 떠 있는 주요 버튼. [visible]이 false면 토스트처럼 화면 아래로 미끄러져 사라진다.
///
/// 목록을 내리면 숨기고 올리면 다시 보이게 하는 데 쓴다 (ScrollDirectionWatcher 참고).
/// 숨은 동안에는 눌리지 않고 화면 읽기에서도 빠진다.
class AppFloatingButton extends StatelessWidget {
  const AppFloatingButton({
    super.key,
    required this.visible,
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  final bool visible;
  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  static const _duration = Duration(milliseconds: 260);

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: !visible,
      child: ExcludeSemantics(
        excluding: !visible,
        child: AnimatedSlide(
          // 버튼 높이의 1.6배만큼 내려 그림자까지 화면 밖으로 보낸다
          offset: visible ? Offset.zero : const Offset(0, 1.6),
          duration: _duration,
          curve: visible ? Curves.easeOutCubic : Curves.easeInCubic,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.18),
                  blurRadius: 20,
                  spreadRadius: -6,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: AppButton(label: label, icon: icon, onPressed: onPressed),
          ),
        ),
      ),
    );
  }
}
