import 'package:yeogicon/core/utils/date_text.dart';
import 'package:yeogicon/features/gifticon/data/models/gifticon.dart';

/// 알림 한 번. 같은 날 알릴 기프티콘을 모두 묶는다
class PlannedAlert {
  const PlannedAlert({required this.at, required this.items});

  /// 알림이 오는 때
  final DateTime at;

  /// 알릴 기프티콘과 그날 남은 날. 급한 것부터
  final List<({Gifticon gifticon, int daysLeft})> items;

  /// 휴대폰 알림 번호. 하루에 하나라 날짜를 쓴다 (20261229)
  int get id => at.year * 10000 + at.month * 100 + at.day;

  String get title {
    if (items.length == 1) {
      final (:gifticon, :daysLeft) = items.single;
      return switch (daysLeft) {
        0 => '${gifticon.shop}, 오늘까지예요',
        1 => '${gifticon.shop}, 내일까지예요',
        _ => '${gifticon.shop}, $daysLeft일 남았어요',
      };
    }
    final allToday = items.every((i) => i.daysLeft == 0);
    return '기프티콘 ${items.length}개가 ${allToday ? '오늘까지예요' : '곧 사라져요'}';
  }

  /// 알림 내용. 잠금 화면에 보이므로 바코드 번호는 넣지 않는다
  String get body {
    if (items.length == 1) {
      final (:gifticon, :daysLeft) = items.single;
      final date = '${DateText.monthDayOrYear(gifticon.expiresAt, at)} ${DateText.weekday(gifticon.expiresAt)}까지';
      return '${gifticon.name}\n${daysLeft == 0 ? '오늘이 지나면 쓸 수 없어요' : date}';
    }
    return [
      for (final (:gifticon, :daysLeft) in items.take(_shownItems)) '${_left(daysLeft)} ${_nameWithShop(gifticon)}',
      if (items.length > _shownItems) '외 ${items.length - _shownItems}개',
    ].join('\n');
  }

  static const _shownItems = 2;

  static String _left(int days) => switch (days) {
    0 => '오늘까지',
    1 => '내일까지',
    _ => '$days일 남음',
  };

  /// 상품명에 브랜드가 이미 있으면(스타벅스 기프티콘) 한 번만 쓴다
  static String _nameWithShop(Gifticon g) => g.name.startsWith(g.shop) ? g.name : '${g.shop} ${g.name}';
}

/// 언제 무엇을 알릴지 계산한다. 휴대폰 기능을 쓰지 않는 계산만 있다
abstract final class AlertPlan {
  /// 한 번에 예약해 두는 알림 수. 아이폰은 앱마다 64개까지만 받는다
  static const maxAlerts = 60;

  /// [daysBefore]일 전마다, 하루 중 [minutes]분(0시부터)에 알린다. [now]가 지난 때는 건너뛴다
  static List<PlannedAlert> of(
    Iterable<Gifticon> gifticons, {
    required Iterable<int> daysBefore,
    required int minutes,
    required DateTime now,
  }) {
    final byTime = <DateTime, List<({Gifticon gifticon, int daysLeft})>>{};
    for (final g in gifticons) {
      if (g.isUsed) continue;
      for (final days in daysBefore.toSet()) {
        final e = g.expiresAt;
        final at = DateTime(e.year, e.month, e.day - days, 0, minutes);
        if (at.isAfter(now)) byTime.putIfAbsent(at, () => []).add((gifticon: g, daysLeft: days));
      }
    }
    final times = byTime.keys.toList()..sort();
    return [
      for (final at in times.take(maxAlerts))
        PlannedAlert(
          at: at,
          items: byTime[at]!
            ..sort((a, b) {
              final order = a.daysLeft.compareTo(b.daysLeft);
              return order != 0 ? order : a.gifticon.shop.compareTo(b.gifticon.shop);
            }),
        ),
    ];
  }
}
