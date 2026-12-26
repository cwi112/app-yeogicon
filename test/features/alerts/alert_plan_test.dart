import 'package:flutter_test/flutter_test.dart';
import 'package:yeogicon/features/alerts/data/alert_plan.dart';
import 'package:yeogicon/features/gifticon/data/models/gifticon.dart';

Gifticon coupon(String shop, String name, DateTime expiresAt, {GifticonStatus status = GifticonStatus.available}) =>
    Gifticon(
      id: '$shop-$name',
      shop: shop,
      name: name,
      barcode: '912044710006',
      expiresAt: expiresAt,
      registeredAt: DateTime(2026, 12, 1),
      status: status,
    );

void main() {
  final now = DateTime(2026, 12, 26, 8);
  List<PlannedAlert> plan(List<Gifticon> items, {List<int> days = const [0, 3], int minutes = 9 * 60, DateTime? at}) =>
      AlertPlan.of(items, daysBefore: days, minutes: minutes, now: at ?? now);

  test('기본은 3일 전과 당일 오전 9시', () {
    final p = plan([coupon('스타벅스', '카페 아메리카노 T', DateTime(2026, 12, 31))]);
    expect(p.map((a) => a.at), [DateTime(2026, 12, 28, 9), DateTime(2026, 12, 31, 9)]);
    expect(p.first.title, '스타벅스, 3일 남았어요');
    expect(p.first.body, '카페 아메리카노 T\n12월 31일 목요일까지');
    expect(p.last.title, '스타벅스, 오늘까지예요');
    expect(p.last.body, '카페 아메리카노 T\n오늘이 지나면 쓸 수 없어요');
    expect(p.last.id, 20261231);
  });

  test('이미 지난 시각은 건너뛴다. 딱 그 시각도 다시 울리지 않는다', () {
    final g = coupon('스타벅스', '라떼', DateTime(2026, 12, 26));
    expect(plan([g]), hasLength(1));
    expect(plan([g], at: DateTime(2026, 12, 26, 9)), isEmpty);
    expect(plan([g], at: DateTime(2026, 12, 26, 9, 1)), isEmpty);
  });

  test('사용한 것과 만료된 것은 알리지 않는다', () {
    expect(
      plan([
        coupon('CU', '상품권', DateTime(2026, 12, 31), status: GifticonStatus.used),
        coupon('GS25', '상품권', DateTime(2026, 12, 25)),
      ]),
      isEmpty,
    );
  });

  test('같은 날은 하나로 묶고, 급한 것부터 두 개만 적는다', () {
    final p = plan([
      coupon('BBQ', '황금올리브치킨', DateTime(2026, 12, 29)),
      coupon('스타벅스', '스타벅스 기프티콘', DateTime(2026, 12, 29)),
      coupon('GS25', '모바일금액권', DateTime(2026, 12, 26)),
    ]);
    expect(p, hasLength(2));
    expect(p.first.title, '기프티콘 3개가 곧 사라져요');
    expect(p.first.body, '오늘까지 GS25 모바일금액권\n3일 남음 BBQ 황금올리브치킨\n외 1개');
    expect(p.last.title, '기프티콘 2개가 오늘까지예요');
    expect(p.last.body, '오늘까지 BBQ 황금올리브치킨\n오늘까지 스타벅스 기프티콘');
  });

  test('해가 바뀌는 날짜와 1일 전 문구', () {
    final p = plan([coupon('CU', '상품권', DateTime(2027, 1, 1))], days: [1, 30]);
    expect(p.single.at, DateTime(2026, 12, 31, 9)); // 30일 전은 이미 지났다
    expect(p.single.title, 'CU, 내일까지예요');
    expect(p.single.body, '상품권\n2027년 1월 1일 금요일까지');
  });

  test('아이폰 한도(64개)를 넘지 않게 가까운 60번까지만', () {
    final many = [for (var i = 1; i <= 100; i++) coupon('가게$i', '상품', DateTime(2026, 12, 26 + i))];
    final p = plan(many, days: [0]);
    expect(p, hasLength(60));
    expect(p.first.at, DateTime(2026, 12, 27, 9));
  });
}
