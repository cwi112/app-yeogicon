import 'package:yeogicon/core/theme/app_colors.dart';
import 'package:yeogicon/core/theme/app_text_styles.dart';
import 'package:yeogicon/core/ui.dart';
import 'package:yeogicon/shared/widgets/dashed_line.dart';

/// 절취선 탭의 칸 하나: 큰 숫자 + 작은 이름. [warn]이면 숫자를 빨갛게 (만료처럼 챙겨야 할 것)
class StubTab {
  const StubTab({required this.label, required this.count, this.warn = false});

  final String label;
  final int count;
  final bool warn;
}

/// 절취선 탭(시안 H). 짙은 홈 위에 칸을 점선으로 나누고, 고른 칸은 흰 쿠폰 조각이 살짝 떠오른다.
///
/// TabBarView와 같은 [controller]를 쓰면 화면을 옆으로 밀 때 흰 조각이 손가락을 따라 옆 칸으로 미끄러진다.
class StubTabBar extends StatelessWidget {
  const StubTabBar({super.key, required this.controller, required this.tabs});

  final TabController controller;
  final List<StubTab> tabs;

  /// 칸 높이와, 고른 칸이 떠오르는 높이
  static const double cellHeight = 58;
  static const double lift = 4;
  static const double height = cellHeight + lift;

  static const double _radius = 16;
  static const double _notch = 5;

  @override
  Widget build(BuildContext context) {
    final animation = controller.animation!;
    return SizedBox(
      height: height,
      child: LayoutBuilder(
        builder: (context, box) {
          final w = box.maxWidth / tabs.length;
          return AnimatedBuilder(
            animation: animation,
            builder: (context, _) {
              final pos = animation.value;
              // 0 = 고르지 않음, 1 = 고름. 밀고 있는 동안은 그 사이 값
              double picked(int i) => (1 - (pos - i).abs()).clamp(0.0, 1.0);
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                    top: lift,
                    child: const DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppColors.well,
                        borderRadius: BorderRadius.all(Radius.circular(_radius)),
                      ),
                    ),
                  ),
                  // 칸 사이 점선: 고른 칸과 붙은 점선은 흐려진다
                  for (var i = 1; i < tabs.length; i++)
                    Positioned(
                      left: i * w - 1,
                      top: lift + 14,
                      bottom: 14,
                      child: Opacity(
                        opacity: [
                          (pos - (i - 1)).abs(),
                          (pos - i).abs(),
                        ].reduce((a, b) => a < b ? a : b).clamp(0.0, 1.0),
                        child: const DashedLine(
                          axis: Axis.vertical,
                          color: AppColors.perforation,
                          thickness: 2,
                          dash: 3,
                          gap: 3,
                        ),
                      ),
                    ),
                  // 떠오른 흰 조각 + 아래 가운데 반원 홈
                  Positioned(
                    left: pos * w,
                    width: w,
                    top: 0,
                    height: cellHeight,
                    child: const DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppColors.paper,
                        borderRadius: BorderRadius.all(Radius.circular(_radius)),
                        boxShadow: [BoxShadow(color: Color(0x1A17202E), blurRadius: 16, offset: Offset(0, 6))],
                      ),
                    ),
                  ),
                  Positioned(
                    left: pos * w + w / 2 - _notch,
                    top: cellHeight - _notch,
                    child: Container(
                      width: _notch * 2,
                      height: _notch * 2,
                      decoration: const BoxDecoration(color: AppColors.canvas, shape: BoxShape.circle),
                    ),
                  ),
                  for (var i = 0; i < tabs.length; i++)
                    Positioned(
                      left: i * w,
                      width: w,
                      top: lift * (1 - picked(i)),
                      height: cellHeight,
                      child: _Cell(tab: tabs[i], picked: picked(i), onTap: () => controller.animateTo(i)),
                    ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class _Cell extends StatelessWidget {
  const _Cell({required this.tab, required this.picked, required this.onTap});

  final StubTab tab;
  final double picked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final countColor = Color.lerp(tab.warn ? AppColors.urgent : AppColors.ink2, AppColors.brand, picked)!;
    final labelColor = Color.lerp(AppColors.muted, AppColors.primary, picked)!;
    return Semantics(
      button: true,
      selected: picked > 0.5,
      label: '${tab.label} ${tab.count}',
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('${tab.count}', style: AppTextStyles.stubCount.copyWith(color: countColor)),
            Text(tab.label, style: AppTextStyles.stubLabel.copyWith(color: labelColor)),
          ],
        ),
      ),
    );
  }
}
