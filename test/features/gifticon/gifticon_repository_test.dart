import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yeogicon/core/database/app_database.dart';
import 'package:yeogicon/features/gifticon/data/models/gifticon.dart';
import 'package:yeogicon/features/gifticon/data/repositories/gifticon_repository.dart';
import 'package:yeogicon/features/gifticon/presentation/widgets/expiry_style.dart';

void main() {
  final now = DateTime(2026, 12, 2, 23, 30); // 밤늦은 시각이어도 날짜 기준으로 센다
  late AppDatabase db;
  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());
  GifticonRepository repo() => GifticonRepository(db, clock: () => now);

  test('남은 날은 날짜 기준: 오늘까지 0, 내일까지 1, 어제까지 -1', () async {
    final r = repo();
    for (final (days, expected) in [(0, 0), (1, 1), (-1, -1)]) {
      await r.add(shop: 's', name: 'n', barcode: '${days + 10}', expiresAt: DateTime(2026, 12, 2 + days, 0, 1));
      expect(r.items.last.daysLeft(r.today), expected);
    }
  });

  test('기한 지남은 사용하지 않았고 날짜가 지난 것만', () async {
    final r = repo();
    await r.add(shop: 's', name: 'n', barcode: '1', expiresAt: DateTime(2026, 12, 1));
    final g = r.items.single;
    expect(g.isExpired(r.today), isTrue);

    await r.setUsed(g.id, used: true);
    expect(r.items.single.isExpired(r.today), isFalse);
    expect(r.items.single.isUsed, isTrue);
    expect(r.items.single.usedAt, DateTime(2026, 12, 2));
  });

  test('저장한 기프티콘은 다시 열어도 그대로 (앱을 껐다 켠 것과 같음)', () async {
    final first = repo();
    final saved = await first.add(
      shop: '스타벅스',
      name: '카페 아메리카노 T',
      barcode: '9120 4471-0006',
      expiresAt: DateTime(2027, 1, 18),
      barcodeFormat: BarcodeFormat.ean13,
      memo: '사이즈업 가능',
    );
    await first.setUsed(saved.id, used: true);

    final reopened = repo();
    await reopened.load();
    final g = reopened.items.single;
    expect(g.id, saved.id);
    expect(g.barcode, '912044710006');
    expect(g.barcodeFormat, BarcodeFormat.ean13);
    expect(g.expiresAt, DateTime(2027, 1, 18));
    expect(g.memo, '사이즈업 가능');
    expect(g.isUsed, isTrue);
  });

  test('종류는 브랜드로 정한다 (직접 입력해도 스타벅스는 카페)', () async {
    final r = repo();
    final a = await r.add(shop: '스타벅스', name: 'n', barcode: '1', expiresAt: DateTime(2027));
    final b = await r.add(shop: '동네가게', name: 'n', barcode: '2', expiresAt: DateTime(2027));
    expect(a.category, GifticonCategory.cafe);
    expect(b.category, GifticonCategory.other);
  });

  test('같은 바코드는 저장하지 않는다 (띄어쓰기가 달라도 같은 번호)', () async {
    final r = repo();
    final first = await r.add(shop: 's', name: 'n', barcode: '912044710006', expiresAt: DateTime(2027));
    await expectLater(
      r.add(shop: 's', name: 'n', barcode: '9120 4471 0006', expiresAt: DateTime(2027)),
      throwsA(isA<DuplicateBarcodeException>().having((e) => e.existing.id, 'existing', first.id)),
    );
    expect(r.items, hasLength(1));
  });

  test('수정·삭제', () async {
    final r = repo();
    final g = await r.add(shop: 's', name: 'n', barcode: '1', expiresAt: DateTime(2027));
    final other = await r.add(shop: 's', name: 'n', barcode: '2', expiresAt: DateTime(2027));

    await r.update(g.copyWith(name: '바뀐 이름'));
    expect(r.find(g.id)!.name, '바뀐 이름');
    // 다른 기프티콘과 같은 바코드로는 못 바꾼다
    await expectLater(r.update(g.copyWith(barcode: '2')), throwsA(isA<DuplicateBarcodeException>()));

    await r.delete(other.id);
    final reopened = repo();
    await reopened.load();
    expect(reopened.items.map((e) => e.name), ['바뀐 이름']);
  });

  test('남은 날 색 규칙: 3일 이하 빨강, 7일 이하 노랑, 그 뒤 초록', () {
    expect(ExpiryStyle.fromDaysLeft(0), ExpiryStyle.urgent);
    expect(ExpiryStyle.fromDaysLeft(7), ExpiryStyle.urgent);
    expect(ExpiryStyle.fromDaysLeft(8), ExpiryStyle.soon);
    expect(ExpiryStyle.fromDaysLeft(14), ExpiryStyle.soon);
    expect(ExpiryStyle.fromDaysLeft(15), ExpiryStyle.relaxed);
  });

  test('바코드 번호는 4자리씩 띄어 쓴다', () {
    final g = Gifticon(
      id: '1',
      shop: 's',
      name: 'n',
      barcode: '912044710385',
      expiresAt: DateTime(2026),
      registeredAt: DateTime(2026),
    );
    expect(g.barcodeText, '9120 4471 0385');
  });
}
