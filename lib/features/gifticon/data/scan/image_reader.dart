import 'package:flutter/services.dart';
import 'package:yeogicon/features/gifticon/data/models/gifticon.dart';

/// 이미지에서 읽은 바코드 하나
class ReadBarcode {
  const ReadBarcode({required this.value, required this.format, required this.box});

  final String value;

  /// 앱이 다시 그릴 수 없는 형식이면 null
  final BarcodeFormat? format;

  /// 이미지 안의 자리. 왼쪽 위가 0, 오른쪽 아래가 1
  final Rect box;
}

/// 이미지에서 읽은 글자 한 줄
class ReadLine {
  const ReadLine({required this.text, required this.box});

  final String text;

  /// 이미지 안의 자리. 왼쪽 위가 0, 오른쪽 아래가 1
  final Rect box;
}

/// 이미지 한 장에서 읽은 것 전부
class ImageReading {
  const ImageReading({this.barcodes = const [], this.lines = const []});

  final List<ReadBarcode> barcodes;
  final List<ReadLine> lines;
}

/// 이미지를 열 수 없음 (깨졌거나 이미지가 아님)
class ImageOpenException implements Exception {
  const ImageOpenException();
}

/// 이미지에서 바코드와 글자를 읽는다. 두 OS 모두 휴대폰 안에서만 읽고 밖으로 보내지 않는다.
///
/// - 안드로이드: 구글 ML Kit (ImageReader.kt)
/// - 아이폰: 애플 Vision (AppDelegate.swift). ML Kit 플러그인은 아이폰에서 한글을 못 읽어 쓰지 않는다
class ImageReader {
  const ImageReader();

  static const _channel = MethodChannel('yeogicon/image_reader');

  /// [text]를 끄면 바코드만 읽는다 (더 빠름)
  Future<ImageReading> read(String path, {bool text = true}) async {
    final Map<String, Object?>? raw;
    try {
      raw = await _channel.invokeMapMethod<String, Object?>('read', {'path': path, 'text': text});
    } on PlatformException catch (e) {
      if (e.code == 'open_failed') throw const ImageOpenException();
      rethrow;
    }
    List<Map<Object?, Object?>> list(String key) => ((raw?[key] as List?) ?? const []).cast<Map<Object?, Object?>>();
    return ImageReading(
      barcodes: [
        for (final b in list('barcodes'))
          ReadBarcode(
            value: b['value']! as String,
            format: BarcodeFormat.values.asNameMap()[b['format']],
            box: _box(b['box']),
          ),
      ],
      lines: [for (final l in list('lines')) ReadLine(text: l['text']! as String, box: _box(l['box']))],
    );
  }

  static Rect _box(Object? raw) {
    final v = (raw! as List).cast<num>();
    return Rect.fromLTRB(v[0].toDouble(), v[1].toDouble(), v[2].toDouble(), v[3].toDouble());
  }
}
