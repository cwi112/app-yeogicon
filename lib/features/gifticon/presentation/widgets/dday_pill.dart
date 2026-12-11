import 'package:yeogicon/core/theme/app_text_styles.dart';
import 'package:yeogicon/core/ui.dart';
import 'package:yeogicon/features/gifticon/data/models/gifticon.dart';
import 'package:yeogicon/features/gifticon/presentation/widgets/expiry_style.dart';

/// 남은 날 알약: D-3 · 오늘 · 만료 · 사용함. 색은 ExpiryStyle 규칙(7일 안 빨강, 14일 안 주황, 그 밖 회색)
class DdayPill extends StatelessWidget {
  const DdayPill({super.key, required this.gifticon, required this.today});

  final Gifticon gifticon;
  final DateTime today;

  static String textOf(Gifticon g, DateTime today) {
    if (g.isUsed) return '사용함';
    final days = g.daysLeft(today);
    if (days < 0) return '만료';
    if (days == 0) return '오늘';
    return 'D-$days';
  }

  @override
  Widget build(BuildContext context) {
    final style = ExpiryStyle.of(gifticon, today);
    return Container(
      constraints: const BoxConstraints(minWidth: 52),
      height: 30,
      padding: const EdgeInsets.symmetric(horizontal: 9),
      alignment: Alignment.center,
      decoration: BoxDecoration(color: style.softColor, borderRadius: BorderRadius.circular(9)),
      child: Text(textOf(gifticon, today), style: AppTextStyles.pill.copyWith(color: style.color)),
    );
  }
}
