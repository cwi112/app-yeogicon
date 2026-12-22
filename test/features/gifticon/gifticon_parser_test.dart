import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:yeogicon/features/gifticon/data/models/gifticon.dart';
import 'package:yeogicon/features/gifticon/data/scan/gifticon_parser.dart';
import 'package:yeogicon/features/gifticon/data/scan/image_reader.dart';

void main() {
  final today = DateTime(2026, 12, 22);

  /// 한 줄: 글자, 위치(위에서 몇 번째 줄), 왼쪽·오른쪽, 글자 높이
  ReadLine line(String text, double row, {double left = 0.3, double right = 0.7, double height = 0.02}) =>
      ReadLine(text: text, box: Rect.fromLTRB(left, row * 0.05, right, row * 0.05 + height));

  ReadBarcode code(String value, {BarcodeFormat? format = BarcodeFormat.code128, double width = 0.6}) =>
      ReadBarcode(value: value, format: format, box: Rect.fromLTWH(0.2, 0.4, width, 0.1));

  ParsedGifticon parse(List<ReadLine> lines, [List<ReadBarcode> barcodes = const []]) => GifticonParser(
    ImageReading(lines: lines, barcodes: barcodes),
    today: today,
  ).parse();

  test('이름표가 있는 쿠폰: 네 칸을 모두 채운다 (점을 쉼표로 읽어도)', () {
    final p = parse(
      [
        line('교환처', 12, left: 0.1, right: 0.2),
        line('유효기간', 13, left: 0.1, right: 0.2),
        line('선물 받은 날', 14, left: 0.1, right: 0.2),
        line('스타벅스', 5),
        line('카페 아메리카노 T', 6, height: 0.03),
        line('9120 4471 0006 2231', 10),
        line('스타벅스', 12, left: 0.8, right: 0.9),
        line('2027.01,18', 13, left: 0.8, right: 0.9),
        line('2027.12.19', 14, left: 0.8, right: 0.9),
      ],
      [code('9120447100062231')],
    );
    expect(p.shop?.value, '스타벅스');
    expect(p.shop?.note, isNull);
    expect(p.name?.value, '카페 아메리카노 T');
    expect(p.expiry?.value, DateTime(2027, 1, 18)); // 선물 받은 날은 더 늦어도 쓰지 않는다
    expect(p.expiry?.note, isNull);
    expect(p.expiry?.box.left, 0.8);
    expect(p.barcode?.value, '9120447100062231');
    expect(p.format, BarcodeFormat.code128);
  });

  test('기간이면 뒤 날짜, 대괄호 브랜드는 상품명에서 뺀다', () {
    final p = parse(
      [line('[GS25] 모바일금액권 5,000원', 2, height: 0.03), line('사용기간 2026.12.01~ 2027.03.31', 8)],
      [code('8801234567893', format: BarcodeFormat.ean13)],
    );
    expect(p.shop?.value, 'GS25');
    expect(p.name?.value, '모바일금액권 5,000원');
    expect(p.expiry?.value, DateTime(2027, 3, 31));
    expect(p.format, BarcodeFormat.ean13);
  });

  group('유효기간 모양', () {
    final cases = {
      '유효기간 2027년 1월 18일까지': DateTime(2027, 1, 18),
      '유효기간: 27.01.18': DateTime(2027, 1, 18),
      '사용기한 2027-1-8': DateTime(2027, 1, 8),
      '유효기간 20270118': DateTime(2027, 1, 18),
      '유효기간 2027.0118': DateTime(2027, 1, 18),
      '12월 31일까지': DateTime(2026, 12, 31),
      '3월 2일까지': DateTime(2027, 3, 2),
      '유효기간 발행일로부터 90일': null,
      '유효기간 2027.02.30': null,
    };
    cases.forEach((text, date) => test(text, () => expect(parse([line(text, 3)]).expiry?.value, date)));

    test('연도가 없거나 이름표가 없으면 확인해 달라고 한다', () {
      expect(parse([line('3월 2일까지', 3)]).expiry?.note, isNotNull);
      expect(parse([line('2027.03.02', 3)]).expiry?.note, isNotNull);
    });
  });

  group('바코드', () {
    test('주소가 든 QR은 빼고 가장 큰 것', () {
      final p = parse(const [], [
        code('https://example.com/event', format: BarcodeFormat.qr, width: 0.9),
        code('1111222233334444', width: 0.7),
      ]);
      expect(p.barcode?.value, '1111222233334444');
      expect(p.barcode?.note, isNull);
    });

    test('다른 번호가 또 있으면 확인해 달라고 한다', () {
      final p = parse(const [], [code('1111222233334444'), code('5555666677778888', width: 0.3)]);
      expect(p.barcode?.note, contains('여러 개'));
    });

    test('바코드를 못 읽으면 숫자 줄로 채운다. 주문번호·전화번호·날짜는 쓰지 않는다', () {
      final p = parse([
        line('주문번호 2026121914302', 1),
        line('010-1234-5678', 2),
        line('2027.01.18', 3),
        line('7100 5544 3322 1199 88', 4),
      ]);
      expect(p.barcode?.value, '710055443322119988');
      expect(p.barcode?.note, isNotNull);
      expect(p.format, BarcodeFormat.code128);
    });

    test('핀 번호만 있으면 번호로 보여 준다', () {
      final p = parse([line('핀번호', 5, left: 0.1, right: 0.2), line('4821-9930-1174-2205', 5, left: 0.6, right: 0.9)]);
      expect(p.barcode?.value, '4821993011742205');
      expect(p.format, BarcodeFormat.none);
    });
  });

  test('이마트24는 이마트로 줄여 읽지 않고, CU는 낱말 속에서 찾지 않는다', () {
    expect(parse([line('이마트24 5천원권', 1)]).shop?.value, '이마트24');
    expect(parse([line('CUCINA 파스타', 1)]).shop, isNull);
    expect(parse([line('CU 모바일 상품권', 1)]).shop?.value, 'CU');
  });

  test('처음 보는 교환처는 적힌 그대로 넣고 확인해 달라고 한다', () {
    final p = parse([line('교환처 동네빵집', 1)]);
    expect(p.shop?.value, '동네빵집');
    expect(p.shop?.note, isNotNull);
  });

  test('기프티콘이 아닌 이미지면 모두 비운다', () => expect(parse([line('오늘 날씨 맑음', 1)]).isEmpty, isTrue));
}
