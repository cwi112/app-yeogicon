import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:yeogicon/features/gifticon/data/models/gifticon.dart';
import 'package:yeogicon/features/gifticon/presentation/widgets/brand_icons.dart';

void main() {
  group('브랜드별 세부 메뉴 아이콘', () {
    test('치킨 브랜드는 종류가 음식이어도 닭다리', () {
      expect(BrandIcons.of('BBQ', GifticonCategory.food), LucideIcons.drumstick);
      expect(BrandIcons.of('교촌치킨', GifticonCategory.food), LucideIcons.drumstick);
    });

    test('버거·피자·빵·아이스크림', () {
      expect(BrandIcons.match('맘스터치'), LucideIcons.hamburger);
      expect(BrandIcons.match('도미노피자'), LucideIcons.pizza);
      expect(BrandIcons.match('파리바게뜨'), LucideIcons.croissant);
      expect(BrandIcons.match('배스킨라빈스'), LucideIcons.iceCreamCone);
      expect(BrandIcons.match('투썸플레이스'), LucideIcons.cakeSlice);
    });

    test('카카오 매장 이름(지점 붙음)과 띄어쓰기·대소문자를 가리지 않음', () {
      expect(BrandIcons.match('스타벅스 강남역점'), LucideIcons.coffee);
      expect(BrandIcons.match('CU 역삼센터점'), LucideIcons.store);
      expect(BrandIcons.match('Burger King'), LucideIcons.hamburger);
    });

    test('이름이 겹치는 브랜드는 구체적인 쪽', () {
      expect(BrandIcons.match('메가박스'), LucideIcons.clapperboard);
      expect(BrandIcons.match('메가MGC커피'), LucideIcons.coffee);
      expect(BrandIcons.match('GS25'), LucideIcons.store);
      expect(BrandIcons.match('GS칼텍스'), LucideIcons.fuel);
      expect(BrandIcons.match('이마트24'), LucideIcons.store);
      expect(BrandIcons.match('이마트'), LucideIcons.shoppingCart);
    });

    test('짧은 영문 이름은 맨 앞일 때만 (cu가 다른 낱말 속에 있으면 아님)', () {
      expect(BrandIcons.match('cucina'), isNull);
    });

    test('모르는 브랜드는 종류 아이콘', () {
      expect(BrandIcons.of('동네가게', GifticonCategory.cafe), LucideIcons.coffee);
      expect(BrandIcons.of('동네가게', GifticonCategory.other), LucideIcons.gift);
    });
  });
}
