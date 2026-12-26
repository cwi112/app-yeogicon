import 'package:get/get.dart';
import 'package:getx_starter_kit/getx_starter_kit.dart';
import 'package:yeogicon/core/theme/app_colors.dart';
import 'package:yeogicon/core/theme/app_text_styles.dart';
import 'package:yeogicon/core/ui.dart';
import 'package:yeogicon/core/utils/date_text.dart';
import 'package:yeogicon/features/alerts/data/alert_center.dart';
import 'package:yeogicon/features/alerts/presentation/alert_permission.dart';

/// 다음 알림이 언제 오는지. 제대로 켜졌는지 바로 알 수 있게 설정과 알림 화면에 둔다
class NextAlertBanner extends StatelessWidget {
  const NextAlertBanner({super.key});

  @override
  Widget build(BuildContext context) => Obx(() {
    final next = Get.find<AlertCenter>().next.value;
    final color = next == null ? AppColors.ink2 : AppColors.cafe;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      decoration: BoxDecoration(
        color: next == null ? AppColors.well : AppColors.brandSoft,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(CupertinoIcons.bell, size: 20, color: color),
          const Width(10),
          Expanded(
            child: Text(
              next == null
                  ? '예정된 알림이 없어요'
                  : '다음 알림은 ${DateText.monthDay(next.at)} ${DateText.weekday(next.at)} '
                        '${DateText.time(next.at.hour * 60 + next.at.minute)}, ${next.items.length}개',
              style: AppTextStyles.label.copyWith(color: color, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  });
}

/// 휴대폰에서 알림을 막아 둔 상태 안내와 켜기 버튼
class AlertBlockedCard extends StatelessWidget {
  const AlertBlockedCard({super.key});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
    decoration: BoxDecoration(color: AppColors.soonSoft, borderRadius: BorderRadius.circular(18)),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('알림이 꺼져 있어요', style: AppTextStyles.itemTitle),
              const Height(2),
              Text('휴대폰에서 허용해야 만료 알림이 와요', style: AppTextStyles.label.copyWith(color: AppColors.ink2)),
            ],
          ),
        ),
        const Width(10),
        FilledButton(
          onPressed: AlertPermission.turnOn,
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.paper,
            minimumSize: const Size(64, 44),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: Text(
            '켜기',
            style: AppTextStyles.label.copyWith(color: AppColors.paper, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    ),
  );
}
