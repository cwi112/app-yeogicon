import 'package:get/get.dart';
import 'package:getx_starter_kit/getx_starter_kit.dart';
import 'package:yeogicon/core/theme/app_colors.dart';
import 'package:yeogicon/core/theme/app_text_styles.dart';
import 'package:yeogicon/core/ui.dart';
import 'package:yeogicon/core/utils/date_text.dart';
import 'package:yeogicon/shared/widgets/app_button.dart';

/// 유효기간 마지막 날 고르기 (시안 v6 "가. 한 달 달력")
///
/// 위: 30일·90일·1년 빠른 버튼 / 가운데: 한 달 달력, 오늘부터 고른 날까지 연한 초록 띠 /
/// 아래: "12월 23일 수요일까지 · 12일 남음"과 정하기 버튼. 결과는 고른 날, 밀어 닫으면 null
abstract final class ExpiryDateSheet {
  static Future<DateTime?> show({required DateTime today, DateTime? initial}) {
    return Get.bottomSheet<DateTime>(
      _Sheet(today: DateText.dateOnly(today), initial: initial == null ? null : DateText.dateOnly(initial)),
      backgroundColor: AppColors.paper,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
      isScrollControlled: true,
    );
  }
}

/// 빠른 버튼: 오늘부터 며칠 뒤까지
enum _Quick {
  days30('30일'),
  days90('90일'),
  year1('1년'),
  custom('직접 고르기');

  const _Quick(this.label);
  final String label;

  DateTime? dateFrom(DateTime today) => switch (this) {
    days30 => today.add(const Duration(days: 30)),
    days90 => today.add(const Duration(days: 90)),
    year1 => DateTime(today.year + 1, today.month, today.day),
    custom => null,
  };
}

class _Sheet extends StatefulWidget {
  const _Sheet({required this.today, required this.initial});

  final DateTime today;
  final DateTime? initial;

  @override
  State<_Sheet> createState() => _SheetState();
}

class _SheetState extends State<_Sheet> {
  late DateTime? _selected = widget.initial;
  late DateTime _month = DateTime((widget.initial ?? widget.today).year, (widget.initial ?? widget.today).month);

  /// 고를 수 있는 달: 1년 전 ~ 5년 뒤 (이미 지난 기프티콘도 적어 둘 수 있게)
  DateTime get _firstMonth => DateTime(widget.today.year - 1, widget.today.month);
  DateTime get _lastMonth => DateTime(widget.today.year + 5, widget.today.month);

  void _select(DateTime d) => setState(() {
    _selected = d;
    _month = DateTime(d.year, d.month);
  });

  /// 직접 고르기: 고른 날을 풀고 오늘이 있는 달로 돌아간다
  void _clear() => setState(() {
    _selected = null;
    _month = DateTime(widget.today.year, widget.today.month);
  });

  void _moveMonth(int delta) => setState(() => _month = DateTime(_month.year, _month.month + delta));

  _Quick get _quick {
    final s = _selected;
    for (final q in _Quick.values) {
      final d = q.dateFrom(widget.today);
      if (d != null && s != null && DateUtils.isSameDay(d, s)) return q;
    }
    return _Quick.custom;
  }

  @override
  Widget build(BuildContext context) {
    final selected = _selected;
    // 키가 작은 화면에서는 창이 화면보다 길어질 수 있어 스크롤되게 한다
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 12, 22, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 38,
                height: 5,
                decoration: BoxDecoration(color: AppColors.line, borderRadius: BorderRadius.circular(3)),
              ),
            ),
            const Height(18),
            Text('유효기간 마지막 날', style: AppTextStyles.sheetSubtitle),
            const Height(16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final q in _Quick.values)
                  _Chip(
                    label: q.label,
                    on: q == _quick,
                    onTap: () {
                      final d = q.dateFrom(widget.today);
                      d == null ? _clear() : _select(d);
                    },
                  ),
              ],
            ),
            const Height(18),
            _MonthHeader(
              month: _month,
              onPrev: _month.isAfter(_firstMonth) ? () => _moveMonth(-1) : null,
              onNext: _month.isBefore(_lastMonth) ? () => _moveMonth(1) : null,
            ),
            const Height(10),
            _MonthGrid(month: _month, today: widget.today, selected: selected, onTap: _select),
            const Height(16),
            _Result(today: widget.today, selected: selected),
            const Height(14),
            Opacity(
              opacity: selected == null ? 0.4 : 1,
              child: AppButton(
                label: '이 날짜로 정하기',
                onPressed: () {
                  if (selected != null) Get.back(result: selected);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.on, required this.onTap});

  final String label;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: on,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          height: 36,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: on ? AppColors.primary : AppColors.canvas,
            borderRadius: BorderRadius.circular(18),
          ),
          // widthFactor 1: 글자 너비만큼만 차지하고 세로 가운데 정렬
          child: Center(
            widthFactor: 1,
            child: Text(label, style: AppTextStyles.bodyStrong.copyWith(color: on ? AppColors.paper : AppColors.ink2)),
          ),
        ),
      ),
    );
  }
}

class _MonthHeader extends StatelessWidget {
  const _MonthHeader({required this.month, required this.onPrev, required this.onNext});

  final DateTime month;
  final VoidCallback? onPrev;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    Widget arrow(IconData icon, String label, VoidCallback? onTap) => Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 34,
          height: 34,
          alignment: Alignment.center,
          decoration: const BoxDecoration(color: AppColors.canvas, shape: BoxShape.circle),
          child: Icon(icon, size: 20, color: onTap == null ? AppColors.placeholder : AppColors.primary),
        ),
      ),
    );
    return Row(
      children: [
        Expanded(child: Text('${month.year}년 ${month.month}월', style: AppTextStyles.monthTitle)),
        arrow(Icons.chevron_left_rounded, '이전 달', onPrev),
        const Width(4),
        arrow(Icons.chevron_right_rounded, '다음 달', onNext),
      ],
    );
  }
}

/// 한 달 달력. 일요일부터 시작. 지난달·다음 달 날짜는 옅게 보여 주기만 한다.
class _MonthGrid extends StatelessWidget {
  const _MonthGrid({required this.month, required this.today, required this.selected, required this.onTap});

  final DateTime month;
  final DateTime today;
  final DateTime? selected;
  final ValueChanged<DateTime> onTap;

  static const _weekdays = ['일', '월', '화', '수', '목', '금', '토'];
  static const double _cellHeight = 42;

  @override
  Widget build(BuildContext context) {
    final first = DateTime(month.year, month.month);
    final daysInMonth = DateUtils.getDaysInMonth(month.year, month.month);
    final leading = first.weekday % 7; // 일요일 0
    final rows = ((leading + daysInMonth) / 7).ceil();
    final sel = selected;
    // 오늘부터 고른 날까지 띠 (고른 날이 오늘 뒤일 때만)
    final rangeEnd = sel != null && sel.isAfter(today) ? sel : null;

    return Column(
      children: [
        Row(
          children: [
            for (var c = 0; c < 7; c++)
              Expanded(
                child: SizedBox(
                  height: 26,
                  child: Center(
                    child: Text(
                      _weekdays[c],
                      style: AppTextStyles.caption.copyWith(
                        fontWeight: FontWeight.w600,
                        color: c == 0 ? AppColors.urgent : AppColors.muted,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        for (var r = 0; r < rows; r++)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Row(
              children: [
                for (var c = 0; c < 7; c++)
                  Expanded(child: _cell(first.add(Duration(days: r * 7 + c - leading)), c, daysInMonth, rangeEnd)),
              ],
            ),
          ),
      ],
    );
  }

  Widget _cell(DateTime raw, int col, int daysInMonth, DateTime? rangeEnd) {
    // Duration 더하기는 서머타임 지역에서 시각이 밀릴 수 있어 날짜만 남긴다
    final d = DateText.dateOnly(raw);
    final inMonth = d.month == month.month;
    if (!inMonth) {
      return SizedBox(
        height: _cellHeight,
        child: Center(
          child: Text('${d.day}', style: AppTextStyles.calendarDay.copyWith(color: AppColors.line)),
        ),
      );
    }
    final isToday = DateUtils.isSameDay(d, today);
    final isSelected = selected != null && DateUtils.isSameDay(d, selected);
    final inRange = rangeEnd != null && !d.isBefore(today) && !d.isAfter(rangeEnd);
    final roundLeft = isToday || col == 0 || d.day == 1;
    final roundRight = DateUtils.isSameDay(d, rangeEnd) || col == 6 || d.day == daysInMonth;
    const r = Radius.circular(14);

    final color = isSelected
        ? AppColors.paper
        : col == 0
        ? AppColors.urgent
        : AppColors.primary;

    return Semantics(
      button: true,
      selected: isSelected,
      label: '${DateText.full(d)}${isToday ? ', 오늘' : ''}',
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onTap(d),
        child: Container(
          height: _cellHeight,
          decoration: inRange
              ? BoxDecoration(
                  color: AppColors.brandSoft,
                  borderRadius: BorderRadius.horizontal(
                    left: roundLeft ? r : Radius.zero,
                    right: roundRight ? r : Radius.zero,
                  ),
                )
              : null,
          alignment: Alignment.center,
          child: Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: isSelected
                ? BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(14))
                : null,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${d.day}',
                  style: AppTextStyles.calendarDay.copyWith(
                    color: color,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
                if (isToday)
                  Container(
                    width: 4,
                    height: 4,
                    margin: const EdgeInsets.only(top: 1),
                    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 고른 날 요약: "12월 23일 수요일까지 · 12일 남음"
class _Result extends StatelessWidget {
  const _Result({required this.today, required this.selected});

  final DateTime today;
  final DateTime? selected;

  @override
  Widget build(BuildContext context) {
    final s = selected;
    final (String left, String right, Color rightColor) = switch (s) {
      null => ('날짜를 골라 주세요', '', AppColors.brand),
      _ => (
        '${DateText.monthDayOrYear(s, today)} ${DateText.weekday(s)}까지',
        switch (DateText.daysBetween(today, s)) {
          0 => '오늘까지',
          final n when n < 0 => '${-n}일 지남',
          final n => '$n일 남음',
        },
        DateText.daysBetween(today, s) < 0 ? AppColors.urgent : AppColors.brand,
      ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(color: AppColors.canvas, borderRadius: BorderRadius.circular(16)),
      child: Row(
        children: [
          Expanded(
            child: Text(
              left,
              style: s == null
                  ? AppTextStyles.body.copyWith(color: AppColors.muted)
                  : AppTextStyles.bodyStrong.copyWith(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ),
          Text(
            right,
            style: AppTextStyles.label.copyWith(fontSize: 14, fontWeight: FontWeight.w700, color: rightColor),
          ),
        ],
      ),
    );
  }
}
