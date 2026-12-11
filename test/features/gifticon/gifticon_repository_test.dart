import 'package:flutter_test/flutter_test.dart';
import 'package:yeogicon/features/gifticon/data/models/gifticon.dart';
import 'package:yeogicon/features/gifticon/data/repositories/gifticon_repository.dart';
import 'package:yeogicon/features/gifticon/presentation/widgets/expiry_style.dart';

void main() {
  final now = DateTime(2026, 12, 2, 23, 30); // 밤늦은 시각이어도 날짜 기준으로 센다
  GifticonRepository repo() => GifticonRepository(clock: () => now);

  test('남은 날은 날짜 기준: 오늘까지 0, 내일까지 1, 어제까지 -1', () {
    final r = repo();
    for (final (days, expected) in [(0, 0), (1, 1), (-1, -1)]) {
      r.add(shop: 's', name: 'n', barcode: '1', expiresAt: DateTime(2026, 12, 2 + days, 0, 1));
      expect(r.items.last.daysLeft(r.today), expected);
    }
  });

  test('기한 지남은 사용하지 않았고 날짜가 지난 것만', () {
    final r = repo()..add(shop: 's', name: 'n', barcode: '1', expiresAt: DateTime(2026, 12, 1));
    final g = r.items.single;
    expect(g.isExpired(r.today), isTrue);

    r.setUsed(g.id, used: true);
    expect(r.items.single.isExpired(r.today), isFalse);
    expect(r.items.single.isUsed, isTrue);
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
      id: '1', shop: 's', name: 'n', barcode: '912044710385',
      expiresAt: DateTime(2026), registeredAt: DateTime(2026),
    );
    expect(g.barcodeText, '9120 4471 0385');
  });
}
