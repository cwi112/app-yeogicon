import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yeogicon/features/gifticon/presentation/add/barcode_input_formatter.dart';
import 'package:yeogicon/features/gifticon/presentation/add/brand_suggestions.dart';

void main() {
  TextEditingValue run(String text, [int? cursor]) => BarcodeInputFormatter().formatEditUpdate(
    TextEditingValue.empty,
    TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: cursor ?? text.length),
    ),
  );

  test('바코드 칸: 띄어쓰기·하이픈·한글을 지우고 4자리씩 띄운다', () {
    expect(run('9120-4471 0385').text, '9120 4471 0385');
    expect(run('번호 12345').text, '1234 5');
    expect(run('1234').text, '1234');
    expect(run('').text, '');
    expect(run('1' * 60).text.replaceAll(' ', ''), hasLength(BarcodeInputFormatter.maxLength));
  });

  test('바코드 칸: 가운데를 고쳐도 커서가 같은 글자 뒤에 남는다', () {
    expect(run('12345').selection.end, 6); // 1234 5|
    expect(run('12934 5678', 3).selection.end, 3); // 129|3 4567 8
    expect(run('12345', 4).selection.end, 4); // 띄어쓰기를 지우면 그 앞에
  });

  test('브랜드 추천: 앞 글자가 맞는 이름 먼저, 다 썼으면 없음', () {
    expect(BrandSuggestions.of('이마'), ['이마트24', '이마트']);
    expect(BrandSuggestions.of('gs'), ['GS25']);
    expect(BrandSuggestions.of('치킨'), hasLength(5));
    expect(BrandSuggestions.of('스타벅스'), isEmpty);
    expect(BrandSuggestions.of(' '), isEmpty);
  });
}
