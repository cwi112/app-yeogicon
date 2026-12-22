import 'package:yeogicon/core/theme/app_colors.dart';
import 'package:yeogicon/core/theme/app_text_styles.dart';
import 'package:yeogicon/core/ui.dart';

/// 색 바탕 위의 두 칸 전환 (바코드 / 원본). 고른 칸은 흰색
class AppSegment extends StatelessWidget {
  const AppSegment({super.key, required this.labels, required this.index, required this.onSelect});

  final List<String> labels;
  final int index;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) => Container(
    height: 44,
    padding: const EdgeInsets.all(4),
    decoration: BoxDecoration(color: AppColors.paper.withValues(alpha: 0.18), borderRadius: BorderRadius.circular(14)),
    child: Row(
      children: [
        for (final (i, label) in labels.indexed)
          Expanded(
            child: Semantics(
              button: true,
              selected: i == index,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onSelect(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: i == index ? AppColors.paper : AppColors.paper.withValues(alpha: 0),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    label,
                    style: AppTextStyles.label.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: i == index ? AppColors.primary : AppColors.paper,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}
