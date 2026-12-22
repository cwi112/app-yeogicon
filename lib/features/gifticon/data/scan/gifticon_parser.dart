import 'dart:ui';

import 'package:yeogicon/features/gifticon/data/models/gifticon.dart';
import 'package:yeogicon/features/gifticon/data/scan/image_reader.dart';
import 'package:yeogicon/features/gifticon/presentation/add/brand_suggestions.dart';

/// 찾은 값 하나
class Found<T> {
  const Found(this.value, this.box, {this.note});

  final T value;

  /// 이미지 안의 자리 (0~1)
  final Rect box;

  /// 자신이 없으면 그 이유. 화면에 노란 안내로 보여 주고 사용자가 원본과 비교하게 한다
  final String? note;
}

/// 이미지에서 찾은 기프티콘 내용. 못 찾은 칸은 null (틀린 값을 채우느니 비워 둔다)
class ParsedGifticon {
  const ParsedGifticon({this.shop, this.name, this.expiry, this.barcode, this.format = BarcodeFormat.code128});

  final Found<String>? shop;
  final Found<String>? name;
  final Found<DateTime>? expiry;
  final Found<String>? barcode;
  final BarcodeFormat format;

  bool get isEmpty => shop == null && name == null && expiry == null && barcode == null;
}

/// 같은 높이에 있는 글자들을 묶은 한 줄 ("유효기간      2027.01.18"은 두 조각으로 읽힌다)
class _Row {
  _Row(this.lines);

  final List<ReadLine> lines;

  String get text => lines.map((l) => l.text).join(' ');

  bool sameHeight(ReadLine l) {
    final a = lines.first.box;
    final overlap = (a.bottom < l.box.bottom ? a.bottom : l.box.bottom) - (a.top > l.box.top ? a.top : l.box.top);
    final small = a.height < l.box.height ? a.height : l.box.height;
    return overlap > small * 0.5;
  }

  /// [test]에 맞는 조각의 자리. 없으면 줄 전체
  Rect boxOf(bool Function(String) test) =>
      lines.where((l) => test(l.text)).firstOrNull?.box ??
      lines.map((l) => l.box).reduce((a, b) => a.expandToInclude(b));
}

/// 읽은 바코드·글자에서 교환처·상품명·유효기간·바코드를 고른다.
///
/// 이미지에 있는 받는 사람 이름·전화번호 같은 것은 쓰지도 저장하지도 않는다.
class GifticonParser {
  GifticonParser(this._reading, {required this.today}) : _rows = _toRows(_reading.lines);

  final ImageReading _reading;
  final DateTime today;
  final List<_Row> _rows;

  static List<_Row> _toRows(List<ReadLine> lines) {
    final sorted = [...lines]..sort((a, b) => a.box.center.dy.compareTo(b.box.center.dy));
    final rows = <_Row>[];
    for (final l in sorted) {
      final row = rows.where((r) => r.sameHeight(l)).lastOrNull;
      row == null ? rows.add(_Row([l])) : row.lines.add(l);
    }
    for (final r in rows) {
      r.lines.sort((a, b) => a.box.left.compareTo(b.box.left));
    }
    return rows;
  }

  static final _expiryLabel = RegExp(r'유\s*효\s*기\s*[간한]|사\s*용\s*기\s*[간한]|교환\s*기[간한]|만료');
  static final _otherDateLabel = RegExp(r'발행|구매|주문|결제|받은|선물한|발송|등록');
  static final _shopLabel = RegExp(r'(교환처|사용처|교환\s*장소|사용\s*매장|브랜드)\s*[:：]?');
  static final _nameLabel = RegExp(r'(상품명|상품\s*이름)\s*[:：]?');
  static final _pinLabel = RegExp(r'핀\s*번호|PIN', caseSensitive: false);
  static final _otherNumberLabel = RegExp(r'주문|전화|고객|문의|센터|승인|사업자');

  ParsedGifticon parse() {
    final shop = _shop();
    final (barcode, format) = _barcode();
    return ParsedGifticon(
      shop: shop.$1,
      name: _name(shop.$1, shop.$2),
      expiry: _expiry(),
      barcode: barcode,
      format: format,
    );
  }

  // ── 바코드 ──

  (Found<String>?, BarcodeFormat) _barcode() {
    // 주소가 든 QR은 광고·이벤트 안내라 뺀다
    final codes = _reading.barcodes.where((b) => !_isUrl(b.value)).toList()
      ..sort((a, b) => b.box.width.compareTo(a.box.width));
    if (codes.isNotEmpty) {
      final best = codes.first;
      final several = codes.any((b) => b.value != best.value);
      final note = several
          ? '바코드가 여러 개 있어요. 원본과 번호를 비교해 주세요'
          : best.format == null
          ? '흔하지 않은 바코드예요. 매장에서는 원본을 보여 주세요'
          : null;
      return (Found(best.value, best.box, note: note), best.format ?? BarcodeFormat.code128);
    }
    // 바코드를 못 읽었으면 바코드 번호로 보이는 긴 숫자 줄을 제안한다
    for (var i = 0; i < _rows.length; i++) {
      final row = _rows[i];
      if (_otherNumberLabel.hasMatch(row.text)) continue;
      for (final line in row.lines) {
        final number = RegExp(r'\d[\d\s\-]{8,}\d').firstMatch(line.text)?.group(0)?.replaceAll(RegExp(r'[\s\-]'), '');
        if (number == null || number.length < 10 || number.length > 24) continue;
        if (RegExp(r'^0(1\d|2|[3-6]\d|70|80)').hasMatch(number) && number.length <= 11) continue; // 전화번호
        if (_datesIn(line.text).isNotEmpty) continue;
        final pin = _pinLabel.hasMatch(row.text) || (i > 0 && _pinLabel.hasMatch(_rows[i - 1].text));
        return pin
            ? (Found(number, line.box, note: '바코드가 없는 쿠폰이에요. 번호로 보여 드릴게요'), BarcodeFormat.none)
            : (Found(number, line.box, note: '바코드를 읽지 못해 숫자로 채웠어요. 원본과 비교해 주세요'), BarcodeFormat.code128);
      }
    }
    return (null, BarcodeFormat.code128);
  }

  static bool _isUrl(String s) => RegExp(r'^(https?:|www\.|[a-z]+://)', caseSensitive: false).hasMatch(s.trim());

  // ── 유효기간 ──

  Found<DateTime>? _expiry() {
    final labeled = <(DateTime, _Row, bool)>[];
    final others = <(DateTime, _Row, bool)>[];
    for (var i = 0; i < _rows.length; i++) {
      final row = _rows[i];
      final dates = _datesIn(row.text);
      if (dates.isEmpty) continue;
      final direct = _expiryLabel.hasMatch(row.text) || row.text.contains('까지');
      // 이름표 바로 아래 줄에 날짜가 있는 배치
      final below = i > 0 && _expiryLabel.hasMatch(_rows[i - 1].text) && _datesIn(_rows[i - 1].text).isEmpty;
      if (!direct && _otherDateLabel.hasMatch(row.text)) continue;
      for (final (date, guessed) in dates) {
        (direct || below ? labeled : others).add((date, row, guessed));
      }
    }
    final from = labeled.isNotEmpty ? labeled : others;
    if (from.isEmpty) return null;
    // 기간(2026.12.19 ~ 2027.01.18)이나 여러 날짜가 있으면 가장 늦은 날
    final (date, row, guessed) = from.reduce((a, b) => b.$1.isAfter(a.$1) ? b : a);
    final note = guessed
        ? '연도가 없어서 추정했어요. 원본과 비교해 주세요'
        : labeled.isEmpty
        ? '유효기간 표시를 찾지 못해 날짜로 골랐어요. 원본과 비교해 주세요'
        : null;
    return Found(date, row.boxOf((t) => _datesIn(t).any((d) => d.$1 == date)), note: note);
  }

  /// 글 속의 날짜들. 두 번째 값은 연도를 추정했는지
  List<(DateTime, bool)> _datesIn(String text) {
    final found = <(DateTime, bool)>[];
    void add(int y, int m, int d, {bool guessed = false}) {
      final date = DateTime(y, m, d);
      if (date.month == m && date.day == d && y >= 2015 && y <= today.year + 20) found.add((date, guessed));
    }

    int n(RegExpMatch m, int i) => int.parse(m.group(i)!);
    // 점을 쉼표로 잘못 읽는 일이 잦다 (2027.01,18)
    for (final m in RegExp(
      r'(?<!\d)(20\d{2}|\d{2})\s*[.,·\-/년]\s*(\d{1,2})\s*[.,·\-/월]\s*(\d{1,2})(?!\d)',
    ).allMatches(text)) {
      final y = n(m, 1);
      add(y < 100 ? 2000 + y : y, n(m, 2), n(m, 3));
    }
    if (found.isEmpty) {
      // 붙여 쓴 날짜(20270118). 유효기간 줄이면 점을 빠뜨리고 읽은 것(2027.0118)도 받는다
      final pattern = _expiryLabel.hasMatch(text)
          ? RegExp(r'(?<!\d)(20\d{2})[^\d가-힣]{0,3}(\d{2})[^\d가-힣]{0,3}(\d{2})(?!\d)')
          : RegExp(r'(?<!\d)(20\d{2})(\d{2})(\d{2})(?!\d)');
      for (final m in pattern.allMatches(text)) {
        add(n(m, 1), n(m, 2), n(m, 3));
      }
    }
    // 연도가 없는 "12월 31일까지": 올해, 이미 지났으면 내년
    if (found.isEmpty && (text.contains('까지') || _expiryLabel.hasMatch(text))) {
      final m = RegExp(r'(?<!\d)(\d{1,2})\s*[월./]\s*(\d{1,2})(?!\d)').firstMatch(text);
      if (m != null) {
        final past = DateTime(today.year, n(m, 1), n(m, 2)).isBefore(today);
        add(today.year + (past ? 1 : 0), n(m, 1), n(m, 2), guessed: true);
      }
    }
    return found;
  }

  // ── 교환처 ──

  /// 찾은 교환처와 그 줄 번호
  (Found<String>?, int?) _shop() {
    for (var i = 0; i < _rows.length; i++) {
      final label = _shopLabel.firstMatch(_rows[i].text);
      if (label == null) continue;
      final value = _rows[i].text.substring(label.end).trim();
      final brand = BrandSuggestions.find(value);
      if (brand != null) return (Found(brand, _rows[i].boxOf((t) => BrandSuggestions.find(t) == brand)), i);
      // 표에 없는 브랜드는 적힌 그대로. 긴 문장(안내 글)은 교환처 이름이 아니다
      if (value.length >= 2 && value.length <= 20) {
        final box = _rows[i].boxOf((t) => t.trim().isNotEmpty && value.endsWith(t.trim()));
        return (Found(value, box, note: '처음 보는 교환처예요. 원본과 비교해 주세요'), i);
      }
    }
    // 이름표가 없으면 맨 위에 나온 아는 브랜드
    Found<String>? first;
    int? at;
    var several = false;
    for (var i = 0; i < _rows.length; i++) {
      final brand = BrandSuggestions.find(_rows[i].text);
      if (brand == null) continue;
      if (first == null) {
        first = Found(brand, _rows[i].boxOf((t) => BrandSuggestions.find(t) == brand));
        at = i;
      } else if (brand != first.value && brand != '문화상품권') {
        // "문화상품권"은 컬쳐랜드·해피머니의 상품 이름에도 들어가서 다른 브랜드로 세지 않는다
        several = true;
      }
    }
    if (first == null || !several) return (first, at);
    return (Found(first.value, first.box, note: '브랜드 이름이 여러 개 보여요. 원본과 비교해 주세요'), at);
  }

  // ── 상품명 ──

  static final _notName = RegExp(
    r'선물|쿠폰|바코드|유의|사용|교환|기간|기한|번호|카카오|저장|광고|안내|고객|문의|주문|결제|수량|매장|까지|이미지|확인|보내|받는|메시지|https?|www',
  );

  Found<String>? _name(Found<String>? shop, int? shopRow) {
    for (final row in _rows) {
      final label = _nameLabel.firstMatch(row.text);
      final value = label == null ? '' : _cleanName(row.text.substring(label.end), shop?.value);
      if (value.length >= 2) return Found(value, row.boxOf((t) => value.contains(t.trim()) || t.contains(value)));
    }
    if (shop == null) return null;

    // 이름표가 없으면 브랜드가 적힌 줄들 근처(위 한 줄 ~ 아래 세 줄)에서 가장 큰 글자
    ReadLine? best;
    for (var i = 0; i < _rows.length; i++) {
      if (BrandSuggestions.find(_rows[i].text) != shop.value && i != shopRow) continue;
      for (var j = i - 1; j <= i + 3; j++) {
        if (j < 0 || j >= _rows.length) continue;
        for (final line in _rows[j].lines) {
          if (!_looksLikeName(line.text, shop.value)) continue;
          if (best == null || line.box.height > best.box.height * 1.05) best = line;
        }
      }
    }
    if (best == null) return null;
    return Found(_cleanName(best.text, shop.value), best.box, note: '상품명이 맞는지 원본과 비교해 주세요');
  }

  bool _looksLikeName(String text, String shop) {
    if (_notName.hasMatch(text) || _shopLabel.hasMatch(text) || _datesIn(text).isNotEmpty) return false;
    final name = _cleanName(text, shop);
    final letters = RegExp('[가-힣A-Za-z]').allMatches(name).length;
    final digits = RegExp(r'\d').allMatches(name).length;
    return letters >= 2 && letters >= digits && name.length <= 50 && BrandSuggestions.find(name) != name;
  }

  /// "[스타벅스] 카페 아메리카노 T" → "카페 아메리카노 T"
  static String _cleanName(String text, String? shop) {
    var s = text.trim();
    final bracket = RegExp(r'^[\[(【]\s*([^\])】]+)[\])】]\s*').firstMatch(s);
    if (bracket != null && bracket.end < s.length && BrandSuggestions.find(bracket.group(1)!) != null) {
      s = s.substring(bracket.end);
    }
    // 브랜드 이름만 있는 줄이면 상품명이 아니다
    if (shop != null && BrandSuggestions.find(s) == shop && s.replaceAll(' ', '').length <= shop.length + 2) return '';
    return s.trim();
  }
}
