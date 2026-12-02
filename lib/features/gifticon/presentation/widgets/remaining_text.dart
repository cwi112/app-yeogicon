/// 남은 기간을 칸 크기에 맞게 줄여 쓰는 규칙. 목록 카드와 바코드 화면이 함께 쓴다.
///
/// | 남은 날 | 짧게 (목록 카드) | 길게 (바코드 화면) |
/// |---|---|---|
/// | 1~99일 | 49 | 49일 |
/// | 100~364일 | 5 개월 | 5개월 |
/// | 1년 이상 | 1 년+ | 1년 2개월 |
abstract final class RemainingText {
  /// 이 날 수부터 일 대신 개월로 쓴다 (3자리 숫자는 떼는 부분에 빡빡함)
  static const monthsFrom = 100;

  /// 1년을 365일, 1개월을 30일로 어림한다. 정확한 날짜는 날짜 줄에 따로 보여 준다.
  static const _daysPerYear = 365;
  static const _daysPerMonth = 30;

  /// 일 단위로 보여 주는지 (아니면 개월·년)
  static bool isDays(int days) => days < monthsFrom;

  /// 목록 카드 떼는 부분 위쪽 이름표
  static String stubLabel(int days) => isDays(days) ? '남은 날' : '남은 기간';

  /// 목록 카드 떼는 부분: (큰 숫자, 작은 단위). 일이면 단위 없이 숫자만
  static (String value, String unit) short(int days) {
    if (isDays(days)) return ('$days', '');
    if (days < _daysPerYear) return ('${days ~/ _daysPerMonth}', '개월');
    final hasMore = days % _daysPerYear >= _daysPerMonth;
    return ('${days ~/ _daysPerYear}', hasMore ? '년+' : '년');
  }

  /// 바코드 화면의 큰 글자: 49일, 5개월, 1년 2개월
  static String long(int days) {
    if (isDays(days)) return '$days일';
    if (days < _daysPerYear) return '${days ~/ _daysPerMonth}개월';
    final years = days ~/ _daysPerYear;
    final months = (days % _daysPerYear) ~/ _daysPerMonth;
    return months == 0 ? '$years년' : '$years년 $months개월';
  }
}
