import 'dart:io';
import 'dart:ui' as ui;

import 'package:barcode_widget/barcode_widget.dart';
import 'package:path_provider/path_provider.dart';
import 'package:yeogicon/core/ui.dart';
import 'package:yeogicon/features/gifticon/data/models/gifticon.dart';
import 'package:yeogicon/features/gifticon/data/repositories/gifticon_repository.dart';
import 'package:yeogicon/features/gifticon/data/scan/image_reader.dart';

/// 바코드 다시 그리기와, 그린 것이 매장에서 읽힐지 스스로 확인하기
abstract final class BarcodeDrawing {
  /// 형식에 맞는 그리기 도구. 번호만 있는 쿠폰은 null
  static Barcode? of(BarcodeFormat format) => switch (format) {
    BarcodeFormat.code128 => Barcode.code128(),
    BarcodeFormat.ean13 => Barcode.ean13(),
    BarcodeFormat.ean8 => Barcode.ean8(),
    BarcodeFormat.upcA => Barcode.upcA(),
    BarcodeFormat.code39 => Barcode.code39(),
    BarcodeFormat.itf => Barcode.itf(),
    BarcodeFormat.qr => Barcode.qrCode(),
    BarcodeFormat.pdf417 => Barcode.pdf417(),
    BarcodeFormat.dataMatrix => Barcode.dataMatrix(),
    BarcodeFormat.none => null,
  };

  /// 정사각형으로 그리는 형식인지
  static bool isSquare(BarcodeFormat format) => format == BarcodeFormat.qr || format == BarcodeFormat.dataMatrix;

  /// 다시 그린 바코드를 믿을 수 없으면, 대신 보여 줄 원본의 바코드 자리를 돌려준다. 믿어도 되면 null
  ///
  /// 1. 원본을 다시 읽어 저장된 번호와 같은 바코드를 찾는다. 없으면 사용자가 번호를 직접 고친 것이라 그린 것을 쓴다
  /// 2. 저장된 값·형식대로 그린 것을 앱이 다시 읽어, 원본과 한 글자라도 다르면 원본 자리를 쓴다
  static Future<Rect?> originalBoxIfUnsafe(
    Gifticon g,
    String imagePath, {
    ImageReader reader = const ImageReader(),
  }) async {
    final original = await reader.read(imagePath, text: false);
    final number = GifticonRepository.normalizeBarcode(g.barcode);
    final source = original.barcodes.where((b) => GifticonRepository.normalizeBarcode(b.value) == number).firstOrNull;
    if (source == null) return null;
    if (source.value != g.barcode || source.format != g.barcodeFormat) return source.box;
    return await _readsBack(g, reader) ? null : source.box;
  }

  static Future<bool> _readsBack(Gifticon g, ImageReader reader) async {
    File? file;
    try {
      final png = await _png(g);
      if (png == null) return false;
      file = File('${(await getTemporaryDirectory()).path}/barcode_check_${g.id}.png');
      await file.writeAsBytes(png);
      final again = await reader.read(file.path, text: false);
      return again.barcodes.any((b) => b.value == g.barcode && b.format == g.barcodeFormat);
    } catch (_) {
      return false; // 그릴 수 없는 번호 등. 원본을 쓰면 안전하다
    } finally {
      if (file != null && await file.exists()) await file.delete();
    }
  }

  static Future<List<int>?> _png(Gifticon g) async {
    final barcode = of(g.barcodeFormat);
    if (barcode == null) return null;
    const margin = 60.0;
    final size = isSquare(g.barcodeFormat) ? const Size(600, 600) : const Size(960, 320);
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)..drawColor(AppPaint.white, BlendMode.src);
    final black = Paint()..color = AppPaint.black;
    for (final e in barcode.make(g.barcode, width: size.width, height: size.height)) {
      if (e is BarcodeBar && e.black) {
        canvas.drawRect(Rect.fromLTWH(e.left + margin, e.top + margin, e.width, e.height), black);
      }
    }
    final image = await recorder.endRecording().toImage(
      (size.width + margin * 2).round(),
      (size.height + margin * 2).round(),
    );
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    return data?.buffer.asUint8List();
  }
}

/// 확인용 그림의 색 (화면 색이 아니라 스캐너용 흑백)
abstract final class AppPaint {
  static const white = Color(0xFFFFFFFF);
  static const black = Color(0xFF000000);
}
