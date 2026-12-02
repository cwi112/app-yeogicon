import 'package:flutter_test/flutter_test.dart';
import 'package:yeogicon/features/gifticon/presentation/widgets/remaining_text.dart';

void main() {
  test('99일까지는 일, 100일부터 개월, 365일부터 년', () {
    expect(RemainingText.short(99), ('99', ''));
    expect(RemainingText.short(100), ('3', '개월'));
    expect(RemainingText.short(364), ('12', '개월'));
    expect(RemainingText.short(365), ('1', '년'));
    expect(RemainingText.short(400), ('1', '년+'));
    expect(RemainingText.short(1825), ('5', '년'));
  });

  test('바코드 화면 글자: 49일, 5개월, 1년, 1년 1개월', () {
    expect(RemainingText.long(49), '49일');
    expect(RemainingText.long(150), '5개월');
    expect(RemainingText.long(365), '1년');
    expect(RemainingText.long(400), '1년 1개월');
  });

  test('떼는 부분 이름표', () {
    expect(RemainingText.stubLabel(49), '남은 날');
    expect(RemainingText.stubLabel(150), '남은 기간');
  });
}
