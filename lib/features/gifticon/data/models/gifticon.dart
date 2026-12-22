import 'package:yeogicon/core/utils/date_text.dart';

/// 기프티콘 종류. 목록의 로고 아이콘·색을 정한다.
enum GifticonCategory { cafe, dessert, food, store, other }

/// 사용 여부. 기한 지남은 날짜로 계산하므로 따로 두지 않는다.
enum GifticonStatus { available, used }

/// 바코드 형식. 이미지에서 읽은 형식 그대로 다시 그려야 매장 스캐너가 원본과 같이 읽는다.
/// 직접 입력하면 [code128] (기프티콘 대부분). [none]은 바코드 없이 번호(PIN)만 있는 쿠폰
///
/// 저장소에는 이름(code128 등)으로 들어가므로 이름을 바꾸지 않는다. 새 형식은 뒤에 더한다.
enum BarcodeFormat { code128, ean13, ean8, upcA, code39, itf, qr, pdf417, dataMatrix, none }

class Gifticon {
  const Gifticon({
    required this.id,
    required this.shop,
    required this.name,
    required this.barcode,
    required this.expiresAt,
    required this.registeredAt,
    this.barcodeFormat = BarcodeFormat.code128,
    this.category = GifticonCategory.other,
    this.status = GifticonStatus.available,
    this.usedAt,
    this.imagePath,
    this.amount,
    this.memo,
    DateTime? updatedAt,
  }) : updatedAt = updatedAt ?? registeredAt;

  /// 고유 번호 (UUID). 나중에 서버에 백업해도 겹치지 않게
  final String id;

  /// 교환처 (스타벅스)
  final String shop;

  /// 상품명 (카페 아메리카노 T)
  final String name;
  final String barcode;
  final BarcodeFormat barcodeFormat;

  /// 유효기간 마지막 날 (이 날까지 쓸 수 있음)
  final DateTime expiresAt;
  final DateTime registeredAt;
  final GifticonCategory category;
  final GifticonStatus status;

  /// "사용했어요"를 누른 날. 사용 가능으로 되돌리면 비운다
  final DateTime? usedAt;

  /// 등록할 때 고른 원본 이미지 (앱 폴더 안 파일 이름). 직접 입력했으면 없음
  final String? imagePath;

  /// 금액권의 금액(원). 선택
  final int? amount;
  final String? memo;

  /// 마지막으로 고친 시각. 나중에 서버와 맞출 때 어느 쪽이 최신인지 본다
  final DateTime updatedAt;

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

  Gifticon copyWith({
    String? shop,
    String? name,
    String? barcode,
    BarcodeFormat? barcodeFormat,
    DateTime? expiresAt,
    GifticonCategory? category,
    GifticonStatus? status,
    DateTime? Function()? usedAt,
    String? Function()? imagePath,
    int? Function()? amount,
    String? Function()? memo,
    DateTime? updatedAt,
  }) => Gifticon(
    id: id,
    shop: shop ?? this.shop,
    name: name ?? this.name,
    barcode: barcode ?? this.barcode,
    barcodeFormat: barcodeFormat ?? this.barcodeFormat,
    expiresAt: expiresAt ?? this.expiresAt,
    registeredAt: registeredAt,
    category: category ?? this.category,
    status: status ?? this.status,
    usedAt: usedAt == null ? this.usedAt : usedAt(),
    imagePath: imagePath == null ? this.imagePath : imagePath(),
    amount: amount == null ? this.amount : amount(),
    memo: memo == null ? this.memo : memo(),
    updatedAt: updatedAt ?? this.updatedAt,
  );
}
