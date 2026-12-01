import 'package:getx_starter_kit/getx_starter_kit.dart';
import 'package:yeogicon/core/theme/app_colors.dart';
import 'package:yeogicon/core/theme/app_text_styles.dart';
import 'package:yeogicon/core/ui.dart';

/// 빈 화면 안내. 아이콘·제목·설명 모두 가운데 정렬
class EmptyView extends StatelessWidget {
  const EmptyView({super.key, required this.icon, required this.title, this.description});

  final IconData icon;
  final String title;
  final String? description;

  @override
  Widget build(BuildContext context) {
    final text = description;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 56,
              height: 56,
              alignment: Alignment.center,
              decoration: const BoxDecoration(color: AppColors.paper, shape: BoxShape.circle),
              child: Icon(icon, size: 28, color: AppColors.muted),
            ),
            const Height(16),
            Text(title, style: AppTextStyles.title, textAlign: TextAlign.center),
            if (text != null) ...[
              const Height(6),
              Text(text, style: AppTextStyles.label.copyWith(color: AppColors.muted), textAlign: TextAlign.center),
            ],
          ],
        ),
      ),
    );
  }
}
