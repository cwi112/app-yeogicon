import 'package:getx_starter_kit/getx_starter_kit.dart';
import 'package:yeogicon/core/theme/app_colors.dart';
import 'package:yeogicon/core/theme/app_text_styles.dart';
import 'package:yeogicon/core/ui.dart';
import 'package:yeogicon/core/utils/date_text.dart';
import 'package:yeogicon/features/gifticon/presentation/widgets/expiry_style.dart';
import 'package:yeogicon/shared/widgets/app_card.dart';

/// 앞으로 2주 동안 날짜별로 만료되는 기프티콘 개수를 막대로 보여 준다.
class ExpiryStrip extends StatelessWidget {
  const ExpiryStrip({super.key, required this.today, required this.counts});

  final DateTime today;

  /// 오늘부터 하루씩 [counts.length]일 동안 만료되는 개수
  final List<int> counts;

  static const double _barArea = 30;

  @override
  Widget build(BuildContext context) {
    final last = today.add(Duration(days: counts.length - 1));
    return AppCard(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('앞으로 2주', style: AppTextStyles.caption),
              Text('${DateText.monthDay(today)} ~ ${last.day}일', style: AppTextStyles.caption),
            ],
          ),
          const Height(10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (var i = 0; i < counts.length; i++)
                Expanded(child: _Day(date: today.add(Duration(days: i)), count: counts[i], isToday: i == 0, index: i)),
            ],
          ),
        ],
      ),
    );
  }
}

class _Day extends StatelessWidget {
  const _Day({required this.date, required this.count, required this.isToday, required this.index});

  final DateTime date;
  final int count;
  final bool isToday;
  final int index;

  @override
  Widget build(BuildContext context) {
    final barHeight = count == 0 ? 4.0 : (8.0 + count * 8).clamp(0, ExpiryStrip._barArea).toDouble();
    final color = count == 0 ? AppColors.line : ExpiryStyle.fromDaysLeft(index).color;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 1.5),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            height: ExpiryStrip._barArea,
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                height: barHeight,
                decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3)),
              ),
            ),
          ),
          const Height(4),
          Text(
            '${date.day}',
            textAlign: TextAlign.center,
            style: AppTextStyles.tiny.copyWith(
              color: isToday ? AppColors.primary : AppColors.muted,
              fontWeight: isToday ? FontWeight.w700 : FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}
