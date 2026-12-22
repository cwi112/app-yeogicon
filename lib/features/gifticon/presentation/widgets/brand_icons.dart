import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:yeogicon/features/gifticon/data/models/gifticon.dart';

/// 교환처(브랜드) 이름으로 고르는 세부 메뉴 아이콘. BBQ면 닭다리, 도미노면 피자
///
/// 표에 없는 브랜드는 기프티콘 종류 아이콘을 쓴다. 위에서부터 먼저 맞는 줄을 쓰므로
/// 이름이 겹치는 것(메가박스·메가커피, GS25·GS칼텍스)은 더 구체적인 줄을 위에 둔다.
abstract final class BrandIcons {
  /// 종류만 알 때의 아이콘
  static IconData ofCategory(GifticonCategory category) => switch (category) {
    GifticonCategory.cafe => LucideIcons.coffee,
    GifticonCategory.dessert => LucideIcons.iceCreamCone,
    GifticonCategory.food => LucideIcons.utensils,
    GifticonCategory.store => LucideIcons.store,
    GifticonCategory.other => LucideIcons.gift,
  };

  /// 브랜드 아이콘, 모르는 브랜드면 종류 아이콘
  static IconData of(String shop, GifticonCategory category) => match(shop) ?? ofCategory(category);

  /// 브랜드로 정한 종류(로고 바탕 색). 모르는 브랜드는 기타
  static GifticonCategory categoryOf(String shop) => switch (match(shop)) {
    LucideIcons.coffee || LucideIcons.cupSoda => GifticonCategory.cafe,
    LucideIcons.donut ||
    LucideIcons.croissant ||
    LucideIcons.cakeSlice ||
    LucideIcons.iceCreamBowl ||
    LucideIcons.iceCreamCone => GifticonCategory.dessert,
    LucideIcons.drumstick ||
    LucideIcons.hamburger ||
    LucideIcons.pizza ||
    LucideIcons.sandwich ||
    LucideIcons.soup ||
    LucideIcons.beef ||
    LucideIcons.fish ||
    LucideIcons.salad ||
    LucideIcons.utensils => GifticonCategory.food,
    LucideIcons.store || LucideIcons.shoppingCart || LucideIcons.shoppingBag => GifticonCategory.store,
    _ => GifticonCategory.other,
  };

  /// 표에서 찾은 아이콘. 없으면 null
  static IconData? match(String shop) {
    final name = _normalize(shop);
    if (name.isEmpty) return null;
    for (final (keywords, icon) in _table) {
      for (final k in keywords) {
        if (_hits(name, k)) return icon;
      }
    }
    return null;
  }

  /// 소문자, 띄어쓰기·기호 없이 ("S-OIL 역삼점" → "soil역삼점")
  static String _normalize(String s) => s.toLowerCase().replaceAll(RegExp(r'[\s\-_.·&()\[\]]'), '');

  /// 영문 3글자 이하(cu, bbq, kfc)는 다른 낱말 속에 섞이기 쉬워 이름 맨 앞일 때만 맞다고 본다
  static bool _hits(String name, String keyword) {
    final short = keyword.length <= 3 && RegExp(r'^[a-z0-9]+$').hasMatch(keyword);
    if (!short) return name.contains(keyword);
    // "cu역삼센터점"은 맞고 "cucina"는 아님: 바로 뒤에 영문이 이어지면 다른 낱말
    return name.startsWith(keyword) &&
        (name.length == keyword.length || !RegExp('[a-z]').hasMatch(name[keyword.length]));
  }

  static final _table = <(List<String>, IconData)>[
    // 영화
    (['cgv', '롯데시네마', 'lottecinema', '메가박스', 'megabox', '씨네큐'], LucideIcons.clapperboard),
    // 주유
    (['gs칼텍스', 'sk에너지', 'skenergy', '에쓰오일', 'soil', '현대오일뱅크', '오일뱅크', '알뜰주유'], LucideIcons.fuel),
    // 편의점
    (['cu', 'gs25', '세븐일레븐', '7eleven', 'seveneleven', '이마트24', 'emart24', '미니스톱', 'ministop'], LucideIcons.store),
    // 치킨
    (
      [
        'bbq',
        '비비큐',
        '교촌',
        'bhc',
        '굽네',
        '처갓집',
        '네네치킨',
        '페리카나',
        '멕시카나',
        '호식이',
        '푸라닭',
        '60계',
        '자담치킨',
        '노랑통닭',
        '또래오래',
        '지코바',
        '바른치킨',
        '깐부치킨',
        '가마치통닭',
        'kfc',
        '파파이스',
        'popeyes',
        '치킨',
      ],
      LucideIcons.drumstick,
    ),
    // 버거
    (
      [
        '맥도날드',
        'mcdonald',
        '버거킹',
        'burgerking',
        '롯데리아',
        'lotteria',
        '맘스터치',
        'momstouch',
        '쉐이크쉑',
        'shakeshack',
        '프랭크버거',
        '노브랜드버거',
        '파이브가이즈',
        'fiveguys',
        '버거',
      ],
      LucideIcons.hamburger,
    ),
    // 피자
    (
      [
        '도미노',
        'domino',
        '피자헛',
        'pizzahut',
        '파파존스',
        'papajohn',
        '미스터피자',
        '피자알볼로',
        '피자스쿨',
        '청년피자',
        '반올림피자',
        '피자마루',
        '59쌀피자',
        '피자나라',
        '피자',
      ],
      LucideIcons.pizza,
    ),
    // 샌드위치·토스트
    (['서브웨이', 'subway', '이삭토스트', '에그드랍', '퀴즈노스', '샌드위치', '토스트'], LucideIcons.sandwich),
    // 도넛
    (['던킨', 'dunkin', '크리스피크림', 'krispykreme', '노티드', '도넛'], LucideIcons.donut),
    // 빵
    (['파리바게뜨', 'parisbaguette', '뚜레쥬르', 'touslesjours', '성심당', '빵', '베이커리', 'bakery'], LucideIcons.croissant),
    // 케이크가 주인 카페
    (['투썸', 'twosome', '케이크'], LucideIcons.cakeSlice),
    // 빙수·요거트
    (['설빙', '요아정', '요거트', '빙수'], LucideIcons.iceCreamBowl),
    // 아이스크림
    (['배스킨', 'baskin', '베스킨', '나뚜루', '하겐다즈', 'haagen', '아이스크림'], LucideIcons.iceCreamCone),
    // 버블티·음료
    (['공차', 'gongcha', '팔공티', '아마스빈', '쥬씨', '스무디킹', '타이거슈가', '버블티'], LucideIcons.cupSoda),
    // 커피
    (
      [
        '스타벅스',
        'starbucks',
        '메가커피',
        '메가mgc',
        '메가엠지씨',
        'megacoffee',
        '컴포즈',
        'compose',
        '빽다방',
        '이디야',
        'ediya',
        '할리스',
        'hollys',
        '폴바셋',
        'paulbassett',
        '커피빈',
        'coffeebean',
        '엔제리너스',
        '탐앤탐스',
        '파스쿠찌',
        '더벤티',
        '매머드',
        '블루보틀',
        'bluebottle',
        '카페베네',
        '커피베이',
        '드롭탑',
        '감성커피',
        '텐퍼센트',
        '커피',
        'coffee',
        '카페',
        'cafe',
      ],
      LucideIcons.coffee,
    ),
    // 죽·국물
    (['본죽', '죽이야기', '국밥', '쌀국수'], LucideIcons.soup),
    // 스테이크·고기
    (['아웃백', 'outback', '빕스', 'vips', '토마호크', '스테이크', '고기'], LucideIcons.beef),
    // 초밥·회
    (['스시', '초밥', '회전초밥'], LucideIcons.fish),
    // 샐러드
    (['샐러디', '샐러드', 'salady'], LucideIcons.salad),
    // 식당·뷔페
    (['애슐리', 'ashley', '한솥', '김밥', '도시락', '뷔페', '레스토랑'], LucideIcons.utensils),
    // 화장품
    (['올리브영', 'oliveyoung', '아리따움', '이니스프리', 'innisfree', '러쉬', 'lush', '시코르', '롭스', '화장품'], LucideIcons.sparkles),
    // 대형마트
    (['이마트', 'emart', '홈플러스', 'homeplus', '롯데마트', '코스트코', 'costco', '노브랜드', '트레이더스'], LucideIcons.shoppingCart),
    // 생활용품
    (['다이소', 'daiso', '무인양품', '이케아'], LucideIcons.shoppingBag),
    // 백화점
    (['신세계', '롯데백화점', '현대백화점', '갤러리아', '백화점', '아울렛'], LucideIcons.handbag),
    // 책
    (['교보문고', '영풍문고', '예스24', 'yes24', '알라딘', '반디앤루니스', '서점'], LucideIcons.bookOpen),
    // 게임·앱
    (['구글플레이', 'googleplay', '앱스토어', '넥슨', '플레이스테이션', '닌텐도'], LucideIcons.gamepad2),
    // 상품권
    (['문화상품권', '컬쳐랜드', 'cultureland', '해피머니', '북앤라이프', '상품권', '기프트카드'], LucideIcons.wallet),
    // 꽃
    (['꽃', '플라워', 'flower'], LucideIcons.flower2),
    // 약국·건강
    (['약국', '올리브약국', '건강'], LucideIcons.pill),
  ];
}
