/// 날짜 계산·한국어 날짜 문구
abstract final class DateText {
  static const _weekdays = ['월요일', '화요일', '수요일', '목요일', '금요일', '토요일', '일요일'];

  /// 시각을 지운 날짜만 (남은 날 계산용)
  static DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  /// [from]에서 [to]까지 남은 날 수. 같은 날이면 0, 지났으면 음수
  static int daysBetween(DateTime from, DateTime to) => dateOnly(to).difference(dateOnly(from)).inHours ~/ 24;

  /// 12월 5일
  static String monthDay(DateTime d) => '${d.month}월 ${d.day}일';

  /// [today]와 같은 해면 12월 5일, 다른 해면 2028년 1월 6일
  static String monthDayOrYear(DateTime d, DateTime today) => d.year == today.year ? monthDay(d) : yearMonthDay(d);

  /// 2026년 12월 5일
  static String yearMonthDay(DateTime d) => '${d.year}년 ${d.month}월 ${d.day}일';

  /// 오전 9:00. [minutes]는 0시부터 센 분
  static String time(int minutes) {
    final hour = minutes ~/ 60;
    final hour12 = hour % 12 == 0 ? 12 : hour % 12;
    return '${hour < 12 ? '오전' : '오후'} $hour12:${'${minutes % 60}'.padLeft(2, '0')}';
  }

  /// 금요일
  static String weekday(DateTime d) => _weekdays[d.weekday - 1];

  /// 2026년 12월 5일 금요일
  static String full(DateTime d) => '${yearMonthDay(d)} ${weekday(d)}';
}
