import 'package:getx_starter_kit/getx_starter_kit.dart';
import 'package:yeogicon/core/theme/app_colors.dart';
import 'package:yeogicon/core/theme/app_text_styles.dart';
import 'package:yeogicon/core/ui.dart';
import 'package:yeogicon/features/alerts/data/alert_plan.dart';

/// 휴대폰에 뜰 알림을 미리 보여 주는 카드 (허용을 묻는 창 위쪽)
class AlertPreview extends StatelessWidget {
  const AlertPreview({super.key, required this.alert});

  final PlannedAlert alert;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: AppColors.canvas, borderRadius: BorderRadius.circular(18)),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 40,
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(10)),
          child: const Icon(Icons.confirmation_number_rounded, size: 20, color: AppColors.paper),
        ),
        const Width(12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(alert.title, style: AppTextStyles.itemTitle),
              const Height(2),
              Text(alert.body, style: AppTextStyles.label.copyWith(color: AppColors.ink2)),
            ],
          ),
        ),
      ],
    ),
  );
}
