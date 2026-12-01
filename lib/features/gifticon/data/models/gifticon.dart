import 'package:yeogicon/core/utils/date_text.dart';

/// 기프티콘 종류. 목록의 로고 아이콘·색을 정한다.
enum GifticonCategory { cafe, dessert, food, store, other }

/// 사용 여부. 기한 지남은 날짜로 계산하므로 따로 두지 않는다.
enum GifticonStatus { available, used }

class Gifticon {
  const Gifticon({
    required this.id,
    required this.shop,
    required this.name,
    required this.barcode,
    required this.expiresAt,
    required this.registeredAt,
    this.category = GifticonCategory.other,
    this.status = GifticonStatus.available,
  });

  final String id;

  /// 교환처 (스타벅스)
  final String shop;

  /// 상품명 (카페 아메리카노 T)
  final String name;
  final String barcode;

  /// 유효기간 마지막 날 (이 날까지 쓸 수 있음)
  final DateTime expiresAt;
  final DateTime registeredAt;
  final GifticonCategory category;
  final GifticonStatus status;

  bool get isUsed => status == GifticonStatus.used;

  /// 오늘부터 유효기간 마지막 날까지 남은 날. 오늘까지면 0, 지났으면 음수
  int daysLeft(DateTime today) => DateText.daysBetween(today, expiresAt);

  bool isExpired(DateTime today) => !isUsed && daysLeft(today) < 0;

  bool isUsable(DateTime today) => !isUsed && daysLeft(today) >= 0;

  /// 바코드 번호를 4자리씩 띄어 쓴 문자열
  String get barcodeText {
    final digits = barcode.replaceAll(' ', '');
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && i % 4 == 0) buffer.write(' ');
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }

  Gifticon copyWith({GifticonStatus? status}) => Gifticon(
        id: id,
        shop: shop,
        name: name,
        barcode: barcode,
        expiresAt: expiresAt,
        registeredAt: registeredAt,
        category: category,
        status: status ?? this.status,
      );
}
