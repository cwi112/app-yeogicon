// 시각 고르기 바퀴. GetX와 같은 쪽 위젯을 쓴다 (core/ui.dart 설명 참고)
// ignore: deprecated_member_use
import 'package:flutter/cupertino.dart'
    show CupertinoDatePicker, CupertinoDatePickerMode, CupertinoTextThemeData, CupertinoTheme, CupertinoThemeData;
import 'package:get/get.dart';
import 'package:getx_starter_kit/getx_starter_kit.dart';
import 'package:yeogicon/core/theme/app_colors.dart';
import 'package:yeogicon/core/theme/app_text_styles.dart';
import 'package:yeogicon/core/ui.dart';
import 'package:yeogicon/features/settings/data/app_settings.dart';
import 'package:yeogicon/shared/widgets/app_button.dart';

/// 알림 시점 고르기 (여러 개). 결과는 고른 날 수, 취소하면 null
abstract final class AlertDaysSheet {
  static Future<List<int>?> show(List<int> initial) => _show(_DaysSheet(initial: initial));
}

/// 알림 시각 고르기 (10분 단위). 결과는 0시부터 센 분, 취소하면 null
abstract final class AlertTimeSheet {
  static Future<int?> show(int initial) => _show(_TimeSheet(initial: initial));
}

Future<T?> _show<T>(Widget sheet) => Get.bottomSheet<T>(
  sheet,
  backgroundColor: AppColors.paper,
  shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
  isScrollControlled: true,
);

/// 두 창의 공통 틀: 손잡이, 제목, 취소 · 저장
class _Frame extends StatelessWidget {
  const _Frame({required this.title, required this.onSave, required this.children, this.canSave = true});

  final String title;
  final VoidCallback onSave;
  final bool canSave;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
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
          const Height(20),
          Text(title, style: AppTextStyles.sheetSubtitle),
          const Height(10),
          ...children,
          const Height(20),
          Row(
            children: [
              Expanded(
                child: AppButton(label: '취소', tone: AppButtonTone.secondary, onPressed: () => Get.back<void>()),
              ),
              const Width(10),
              Expanded(
                child: AppButton(label: '저장', dimmed: !canSave, onPressed: onSave),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

class _DaysSheet extends StatefulWidget {
  const _DaysSheet({required this.initial});

  final List<int> initial;

  @override
  State<_DaysSheet> createState() => _DaysSheetState();
}

class _DaysSheetState extends State<_DaysSheet> {
  late final _picked = {...widget.initial};

  @override
  Widget build(BuildContext context) => _Frame(
    title: '언제 알려 드릴까요?',
    canSave: _picked.isNotEmpty,
    onSave: () {
      if (_picked.isNotEmpty) Get.back(result: _picked.toList()..sort());
    },
    children: [
      for (final (i, days) in AppSettings.alertDayChoices.indexed) ...[
        if (i > 0) const Divider(height: 1, thickness: 1, color: AppColors.divider),
        _DayRow(
          days: days,
          picked: _picked.contains(days),
          onTap: () => setState(() => _picked.contains(days) ? _picked.remove(days) : _picked.add(days)),
        ),
      ],
      const Height(12),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(color: AppColors.canvas, borderRadius: BorderRadius.circular(14)),
        child: Text(
          _picked.isEmpty ? '하나 이상 골라 주세요' : '기프티콘 하나에 알림이 최대 ${_picked.length}번 와요',
          style: AppTextStyles.label.copyWith(color: _picked.isEmpty ? AppColors.urgent : AppColors.ink2),
        ),
      ),
    ],
  );
}

class _DayRow extends StatelessWidget {
  const _DayRow({required this.days, required this.picked, required this.onTap});

  final int days;
  final bool picked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    checked: picked,
    child: InkWell(
      onTap: onTap,
      child: SizedBox(
        height: 50,
        child: Row(
          children: [
            Text(AppSettings.dayText(days), style: AppTextStyles.field),
            const Width(8),
            Expanded(child: Text(days == 30 ? '금액권 연장 신청할 때 좋아요' : '', style: AppTextStyles.caption)),
            Icon(
              picked ? Icons.check_box_rounded : Icons.check_box_outline_blank_rounded,
              size: 26,
              color: picked ? AppColors.brand : AppColors.placeholder,
            ),
          ],
        ),
      ),
    ),
  );
}

class _TimeSheet extends StatefulWidget {
  const _TimeSheet({required this.initial});

  final int initial;

  @override
  State<_TimeSheet> createState() => _TimeSheetState();
}

class _TimeSheetState extends State<_TimeSheet> {
  late int _minutes = widget.initial;

  @override
  Widget build(BuildContext context) => _Frame(
    title: '몇 시에 알려 드릴까요?',
    onSave: () => Get.back(result: _minutes),
    children: [
      SizedBox(
        height: 180,
        child: CupertinoTheme(
          data: CupertinoThemeData(
            textTheme: CupertinoTextThemeData(dateTimePickerTextStyle: AppTextStyles.sheetSubtitle),
          ),
          child: CupertinoDatePicker(
            mode: CupertinoDatePickerMode.time,
            minuteInterval: 10,
            initialDateTime: DateTime(2026, 1, 1, 0, widget.initial),
            onDateTimeChanged: (t) => _minutes = t.hour * 60 + t.minute,
          ),
        ),
      ),
    ],
  );
}
