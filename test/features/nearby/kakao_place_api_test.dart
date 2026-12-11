import 'package:flutter_test/flutter_test.dart';
import 'package:yeogicon/features/nearby/data/kakao_place_api.dart';

void main() {
  test('매장 이름에 브랜드가 있는 것만 남긴다', () {
    expect(KakaoPlaceApi.matchesShop('스타벅스', '스타벅스 서울역사점'), isTrue);
    expect(KakaoPlaceApi.matchesShop('BBQ', 'BBQ 서울역트윈시티점'), isTrue);
    expect(KakaoPlaceApi.matchesShop('BBQ', '화석구이'), isFalse);
  });

  test('띄어쓰기·대소문자·한글 이름이 달라도 같은 브랜드로 본다', () {
    expect(KakaoPlaceApi.matchesShop('BBQ', '비비큐 서울시청점'), isTrue);
    expect(KakaoPlaceApi.matchesShop('GS25', 'gs25 서울역점'), isTrue);
    expect(KakaoPlaceApi.matchesShop('투썸플레이스', '투썸 플레이스 용산점'), isTrue);
  });
}
