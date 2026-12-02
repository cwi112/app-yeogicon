import 'package:get/get.dart';
import 'package:yeogicon/core/utils/date_text.dart';
import 'package:yeogicon/features/gifticon/data/models/gifticon.dart';

/// 기프티콘 저장소. 여러 화면이 같은 목록을 보도록 앱 전체에서 하나만 쓴다(AppBinding).
///
/// 지금은 메모리에만 들고 있어 앱을 끄면 사라진다. 휴대폰 저장(또는 서버)을 붙일 때
/// 이 클래스 안만 바꾸면 화면 코드는 그대로 쓸 수 있다.
class GifticonRepository {
  GifticonRepository({DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  final DateTime Function() _clock;

  /// 화면이 Obx로 지켜보는 목록. 바뀌면 화면이 자동으로 다시 그려진다.
  final RxList<Gifticon> items = <Gifticon>[].obs;

  DateTime get today => DateText.dateOnly(_clock());

  Gifticon? find(String id) => items.firstWhereOrNull((g) => g.id == id);

  void add({
    required String shop,
    required String name,
    required String barcode,
    required DateTime expiresAt,
    GifticonCategory category = GifticonCategory.other,
  }) {
    items.add(Gifticon(
      id: _clock().microsecondsSinceEpoch.toString(),
      shop: shop,
      name: name,
      barcode: barcode,
      expiresAt: DateText.dateOnly(expiresAt),
      registeredAt: today,
      category: category,
    ));
  }

  void setUsed(String id, {required bool used}) {
    final index = items.indexWhere((g) => g.id == id);
    if (index < 0) return;
    items[index] = items[index].copyWith(status: used ? GifticonStatus.used : GifticonStatus.available);
  }

  /// 화면 확인용 예시 데이터. 휴대폰 저장을 붙이면 지운다.
  void seedSamples() {
    final t = today;
    Gifticon sample(String id, String shop, String name, int days, GifticonCategory category,
            {bool used = false}) =>
        Gifticon(
          id: id,
          shop: shop,
          name: name,
          barcode: '91204471${id.padLeft(4, '0')}',
          expiresAt: t.add(Duration(days: days)),
          registeredAt: t.subtract(const Duration(days: 12)),
          category: category,
          status: used ? GifticonStatus.used : GifticonStatus.available,
        );

    items.assignAll([
      sample('1', '스타벅스', '카페 아메리카노 T', 3, GifticonCategory.cafe),
      sample('2', '배스킨라빈스', '파인트 아이스크림', 6, GifticonCategory.dessert),
      sample('3', 'BBQ', '황금올리브 치킨 한 마리', 7, GifticonCategory.food),
      sample('4', 'CU', '모바일 상품권 1만원', 10, GifticonCategory.store),
      sample('5', '투썸플레이스', '스트로베리 초콜릿 생크림', 10, GifticonCategory.dessert),
      sample('6', 'GS25', '모바일 상품권 5천원', 49, GifticonCategory.store),
      sample('10', '교보문고', '기프트카드 2만원', 150, GifticonCategory.other),
      sample('11', '올리브영', '기프트카드 3만원', 400, GifticonCategory.store),
      sample('7', '메가MGC커피', '아이스 아메리카노', 20, GifticonCategory.cafe, used: true),
      sample('8', '맘스터치', '싸이버거 세트', 15, GifticonCategory.food, used: true),
      sample('9', '이디야커피', '카페라떼 R', -2, GifticonCategory.cafe),
    ]);
  }
}
