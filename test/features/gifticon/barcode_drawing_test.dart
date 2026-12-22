import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yeogicon/core/database/app_database.dart';
import 'package:yeogicon/features/gifticon/data/models/gifticon.dart';
import 'package:yeogicon/features/gifticon/data/repositories/gifticon_repository.dart';
import 'package:yeogicon/features/gifticon/data/scan/barcode_drawing.dart';
import 'package:yeogicon/features/gifticon/data/scan/gifticon_images.dart';
import 'package:yeogicon/features/gifticon/data/scan/image_reader.dart';

/// 원본과 다시 그린 그림을 읽은 결과를 정해 둔 가짜
class _FakeReader extends ImageReader {
  _FakeReader({required this.original, this.redrawn});

  final ReadBarcode original;
  final ReadBarcode? redrawn;

  @override
  Future<ImageReading> read(String path, {bool text = true}) async =>
      ImageReading(barcodes: [?(path == 'original.png' ? original : redrawn)]);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory temp;

  setUp(() {
    temp = Directory.systemTemp.createTempSync('yeogicon_test');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (_) async => temp.path,
    );
  });
  tearDown(() => temp.deleteSync(recursive: true));

  const box = Rect.fromLTRB(0.1, 0.4, 0.9, 0.5);
  ReadBarcode read(String value, [BarcodeFormat? format = BarcodeFormat.code128]) =>
      ReadBarcode(value: value, format: format, box: box);

  Gifticon gifticon(String barcode, [BarcodeFormat format = BarcodeFormat.code128]) => Gifticon(
    id: 'a',
    shop: '스타벅스',
    name: '아메리카노',
    barcode: barcode,
    barcodeFormat: format,
    expiresAt: DateTime(2027),
    registeredAt: DateTime(2026),
  );

  Future<Rect?> check(Gifticon g, ReadBarcode original, ReadBarcode? redrawn) => BarcodeDrawing.originalBoxIfUnsafe(
    g,
    'original.png',
    reader: _FakeReader(original: original, redrawn: redrawn),
  );

  test('다시 그린 것이 원본과 똑같이 읽히면 그린 것을 쓴다', () async {
    expect(await check(gifticon('12345678'), read('12345678'), read('12345678')), isNull);
  });

  test('다시 그린 것이 안 읽히거나 다르게 읽히면 원본을 쓴다', () async {
    expect(await check(gifticon('12345678'), read('12345678'), null), box);
    expect(await check(gifticon('12345678'), read('12345678'), read('1234567')), box);
    expect(await check(gifticon('12345678'), read('12345678'), read('12345678', BarcodeFormat.code39)), box);
  });

  test('원본에 하이픈이 있거나 그릴 수 없는 형식이면 원본을 쓴다', () async {
    expect(await check(gifticon('12345678'), read('1234-5678'), read('12345678')), box);
    expect(await check(gifticon('12345678'), read('12345678', null), read('12345678')), box);
    // 마지막 확인 숫자가 틀린 EAN-13은 그릴 수 없다
    expect(
      await check(gifticon('8801234567890', BarcodeFormat.ean13), read('8801234567890', BarcodeFormat.ean13), null),
      box,
    );
  });

  test('번호를 직접 고쳤으면 고친 번호로 그린 것을 쓴다', () async {
    expect(await check(gifticon('99999999'), read('12345678'), null), isNull);
  });

  test('이미지는 앱 폴더에 복사되고, 기프티콘을 지우면 같이 지워진다. 등록하다 만 것은 정리한다', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final images = GifticonImages(Directory('${temp.path}/images')..createSync());
    final repository = GifticonRepository(db, images: images);
    final source = File('${temp.path}/shot.PNG')..writeAsBytesSync([1, 2, 3]);

    final kept = await images.add(source.path);
    final unused = await images.add(source.path);
    source.deleteSync(); // 갤러리에서 지워도 남는다
    final g = await repository.add(
      shop: '스타벅스',
      name: '아메리카노',
      barcode: '12345678',
      expiresAt: DateTime(2027),
      imagePath: kept,
    );
    expect(kept, endsWith('.png'));

    await repository.removeUnusedImages();
    expect(repository.imageOf(g)?.existsSync(), isTrue);
    expect(images.file(unused).existsSync(), isFalse);

    await repository.delete(g.id);
    expect(images.file(kept).existsSync(), isFalse);
  });
}
