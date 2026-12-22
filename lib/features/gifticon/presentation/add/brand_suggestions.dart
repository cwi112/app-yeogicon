/// 교환처를 쓰는 동안 보여 줄 추천 이름.
///
/// 이름은 주변 매장 찾기(카카오 검색)에도 그대로 쓰이므로 정식 이름으로 적는다.
abstract final class BrandSuggestions {
  static const _names = [
    '스타벅스', '투썸플레이스', '이디야커피', '메가MGC커피', '컴포즈커피', '빽다방', '할리스', '폴바셋', '커피빈', //
    '엔제리너스', '탐앤탐스', '파스쿠찌', '더벤티', '매머드커피', '블루보틀', '공차', '쥬씨', '스무디킹', //
    '배스킨라빈스', '하겐다즈', '나뚜루', '설빙', '요아정', '던킨', '크리스피크림도넛', '노티드', //
    '파리바게뜨', '뚜레쥬르', '성심당', //
    'BBQ', 'BHC', '교촌치킨', '굽네치킨', '처갓집양념치킨', '네네치킨', '페리카나', '멕시카나', '푸라닭', //
    '60계치킨', '자담치킨', '노랑통닭', '호식이두마리치킨', 'KFC', '파파이스', //
    '맥도날드', '버거킹', '롯데리아', '맘스터치', '쉐이크쉑', '노브랜드버거', '프랭크버거', //
    '도미노피자', '피자헛', '파파존스', '미스터피자', '피자알볼로', '서브웨이', '이삭토스트', '에그드랍', //
    '본죽', '아웃백', '빕스', '애슐리', '샐러디', '한솥도시락', //
    'CU', 'GS25', '세븐일레븐', '이마트24', '미니스톱', //
    '이마트', '홈플러스', '롯데마트', '코스트코', '다이소', '올리브영', '신세계백화점', '롯데백화점', '현대백화점', //
    'CGV', '롯데시네마', '메가박스', '교보문고', '영풍문고', '예스24', '알라딘', '문화상품권', '컬쳐랜드', '해피머니', //
  ];

  /// 쿠폰 이미지에 정식 이름과 다르게 적히는 이름
  static const _aliases = {
    '비비큐': 'BBQ', '비에이치씨': 'BHC', '이디야': '이디야커피', '메가커피': '메가MGC커피', '메가엠지씨커피': '메가MGC커피', //
    '컴포즈': '컴포즈커피', '투썸': '투썸플레이스', '할리스커피': '할리스', '매머드': '매머드커피', '베스킨라빈스': '배스킨라빈스', //
    '파리바게트': '파리바게뜨', '뚜레주르': '뚜레쥬르', '던킨도너츠': '던킨', '크리스피크림': '크리스피크림도넛', //
    '교촌': '교촌치킨', '굽네': '굽네치킨', '처갓집': '처갓집양념치킨', '도미노': '도미노피자', '이삭': '이삭토스트', //
    '씨유': 'CU', '지에스25': 'GS25', '이마트 24': '이마트24', '씨지브이': 'CGV', '신세계상품권': '신세계백화점', //
    'starbucks': '스타벅스', 'twosome': '투썸플레이스', 'baskin': '배스킨라빈스', 'dunkin': '던킨', 'ediya': '이디야커피', //
    '7-eleven': '세븐일레븐', 'emart24': '이마트24', 'burger king': '버거킹', 'mcdonald': '맥도날드', 'domino': '도미노피자', //
  };

  /// [text] 안에 들어 있는 브랜드의 정식 이름. 여러 개면 가장 길게 맞은 것(이마트24 > 이마트). 없으면 null
  static String? find(String text) {
    final key = _key(text);
    String? best;
    var length = 0;
    void consider(String word, String name) {
      final k = _key(word);
      if (k.length <= length) return;
      // 영문 3글자 이하(CU, BBQ)는 다른 낱말에 섞이기 쉬워, 앞뒤에 영문이 없고 대문자일 때만 맞다고 본다
      final hit = RegExp(r'^[a-z]{1,3}$').hasMatch(k)
          ? RegExp('(?<![A-Za-z])${k.toUpperCase()}(?![A-Za-z])').hasMatch(text)
          : key.contains(k);
      if (!hit) return;
      best = name;
      length = k.length;
    }

    for (final name in _names) {
      consider(name, name);
    }
    _aliases.forEach(consider);
    return best;
  }

  static String _key(String s) => s.toLowerCase().replaceAll(RegExp(r'\s'), '');

  /// [input]이 들어간 이름. 그 글자로 시작하는 이름이 먼저. 이미 다 썼으면 빈 목록
  static List<String> of(String input, {int max = 5}) {
    final key = _key(input);
    if (key.isEmpty || _names.any((n) => _key(n) == key)) return const [];
    return [
      ..._names.where((n) => _key(n).startsWith(key)),
      ..._names.where((n) => _key(n).indexOf(key) > 0),
    ].take(max).toList();
  }
}
