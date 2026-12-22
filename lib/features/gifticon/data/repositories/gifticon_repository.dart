import 'dart:io';

import 'package:drift/drift.dart';
import 'package:get/get.dart';
import 'package:uuid/uuid.dart';
import 'package:yeogicon/core/database/app_database.dart';
import 'package:yeogicon/core/utils/date_text.dart';
import 'package:yeogicon/features/gifticon/data/models/gifticon.dart';
import 'package:yeogicon/features/gifticon/data/scan/gifticon_images.dart';
import 'package:yeogicon/features/gifticon/presentation/widgets/brand_icons.dart';

/// 같은 바코드 번호의 기프티콘이 이미 있어서 저장하지 않았을 때
class DuplicateBarcodeException implements Exception {
  const DuplicateBarcodeException(this.existing);

  /// 이미 등록된 기프티콘
  final Gifticon existing;
}

/// 기프티콘 저장소. 여러 화면이 같은 목록을 보도록 앱 전체에서 하나만 쓴다.
///
/// 휴대폰 안 데이터베이스([AppDatabase])에 저장하고, 화면은 [items]를 본다.
/// 쓰는 곳은 이 클래스뿐이라, DB에 쓸 때마다 [items]도 같이 바꾼다 (DB를 다시 읽지 않음).
class GifticonRepository {
  GifticonRepository(this._db, {this.images, DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _clock;

  /// 원본 이미지 보관함. 이미지를 쓰지 않는 테스트에서는 없음
  final GifticonImages? images;
  static const _uuid = Uuid();

  /// 화면이 Obx로 지켜보는 목록. 바뀌면 화면이 자동으로 다시 그려진다.
  final RxList<Gifticon> items = <Gifticon>[].obs;

  DateTime get today => DateText.dateOnly(_clock());

  /// 저장된 기프티콘을 읽어 온다. 앱이 켜질 때 한 번 (첫 화면 전에)
  Future<void> load() async {
    final rows = await (_db.select(_db.gifticons)..orderBy([(t) => OrderingTerm.asc(t.registeredAt)])).get();
    items.assignAll(rows.map(_fromRow));
  }

  /// 등록하다 만 이미지 정리. [load]로 목록을 읽은 뒤, 앱이 켜질 때 한 번
  Future<void> removeUnusedImages() async => images?.removeUnused({for (final g in items) ?g.imagePath});

  /// 원본 이미지 파일. 직접 입력한 기프티콘이면 null
  File? imageOf(Gifticon g) {
    final name = g.imagePath;
    return name == null ? null : images?.file(name);
  }

  Gifticon? find(String id) => items.firstWhereOrNull((g) => g.id == id);

  /// 바코드 번호가 같은 기프티콘 ([exceptId]는 빼고 = 수정 중인 자기 자신)
  Gifticon? findByBarcode(String barcode, {String? exceptId}) {
    final key = normalizeBarcode(barcode);
    return items.firstWhereOrNull((g) => g.id != exceptId && normalizeBarcode(g.barcode) == key);
  }

  /// 띄어쓰기·하이픈을 뺀 번호 (붙여 넣은 번호도 같게 본다)
  static String normalizeBarcode(String s) => s.replaceAll(RegExp(r'[\s\-]'), '');

  /// 새로 저장한다. 같은 바코드가 있으면 [DuplicateBarcodeException]. 종류는 브랜드로 정한다
  Future<Gifticon> add({
    required String shop,
    required String name,
    required String barcode,
    required DateTime expiresAt,
    BarcodeFormat barcodeFormat = BarcodeFormat.code128,
    GifticonCategory? category,
    String? imagePath,
    int? amount,
    String? memo,
  }) async {
    final number = normalizeBarcode(barcode);
    final existing = findByBarcode(number);
    if (existing != null) throw DuplicateBarcodeException(existing);
    final g = Gifticon(
      id: _uuid.v4(),
      shop: shop,
      name: name,
      barcode: number,
      barcodeFormat: barcodeFormat,
      expiresAt: DateText.dateOnly(expiresAt),
      registeredAt: today,
      category: category ?? BrandIcons.categoryOf(shop),
      imagePath: imagePath,
      amount: amount,
      memo: memo,
      updatedAt: _clock(),
    );
    await _db.into(_db.gifticons).insert(_toRow(g));
    items.add(g);
    return g;
  }

  /// 고친 내용을 저장한다. 바코드를 바꿔 다른 기프티콘과 같아지면 [DuplicateBarcodeException]
  Future<Gifticon> update(Gifticon edited) async {
    final number = normalizeBarcode(edited.barcode);
    final existing = findByBarcode(number, exceptId: edited.id);
    if (existing != null) throw DuplicateBarcodeException(existing);
    final g = edited.copyWith(barcode: number, expiresAt: DateText.dateOnly(edited.expiresAt), updatedAt: _clock());
    await _db.update(_db.gifticons).replace(_toRow(g));
    _replace(g);
    return g;
  }

  Future<void> delete(String id) async {
    await (_db.delete(_db.gifticons)..where((t) => t.id.equals(id))).go();
    final image = find(id)?.imagePath;
    items.removeWhere((g) => g.id == id);
    if (image != null) await images?.remove(image);
  }

  Future<void> setUsed(String id, {required bool used}) async {
    final g = find(id);
    if (g == null) return;
    await update(
      g.copyWith(status: used ? GifticonStatus.used : GifticonStatus.available, usedAt: () => used ? today : null),
    );
  }

  void _replace(Gifticon g) {
    final index = items.indexWhere((e) => e.id == g.id);
    if (index >= 0) items[index] = g;
  }

  static Gifticon _fromRow(GifticonRow r) => Gifticon(
    id: r.id,
    shop: r.shop,
    name: r.name,
    barcode: r.barcode,
    barcodeFormat: r.barcodeFormat,
    expiresAt: r.expiresAt,
    registeredAt: r.registeredAt,
    category: r.category,
    status: r.status,
    usedAt: r.usedAt,
    imagePath: r.imagePath,
    amount: r.amount,
    memo: r.memo,
    updatedAt: r.updatedAt,
  );

  static GifticonRow _toRow(Gifticon g) => GifticonRow(
    id: g.id,
    shop: g.shop,
    name: g.name,
    barcode: g.barcode,
    barcodeFormat: g.barcodeFormat,
    category: g.category,
    status: g.status,
    expiresAt: g.expiresAt,
    registeredAt: g.registeredAt,
    usedAt: g.usedAt,
    imagePath: g.imagePath,
    amount: g.amount,
    memo: g.memo,
    updatedAt: g.updatedAt,
  );

  /// 화면 확인·테스트용 예시 데이터. 저장된 기프티콘이 하나도 없을 때만 넣는다.
  /// 출시 앱에서는 부르지 않는다 (개발할 때 `--dart-define=SAMPLE_DATA=true`)
  Future<void> seedSamples() async {
    if (items.isNotEmpty) return;
    final t = today;
    Gifticon sample(String id, String shop, String name, int days, GifticonCategory category, {bool used = false}) =>
        Gifticon(
          id: 'sample-$id',
          shop: shop,
          name: name,
          barcode: '91204471${id.padLeft(4, '0')}',
          expiresAt: t.add(Duration(days: days)),
          registeredAt: t.subtract(const Duration(days: 12)),
          category: category,
          status: used ? GifticonStatus.used : GifticonStatus.available,
          usedAt: used ? t.subtract(const Duration(days: 2)) : null,
        );

    final samples = [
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
    ];
    await _db.batch((b) => b.insertAll(_db.gifticons, samples.map(_toRow)));
    items.assignAll(samples);
  }
}
