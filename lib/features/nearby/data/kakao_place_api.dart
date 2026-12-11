import 'package:dio/dio.dart';
import 'package:yeogicon/core/config/app_env.dart';

/// 지도에 찍을 매장 하나
class NearbyPlace {
  const NearbyPlace({
    required this.id,
    required this.shop,
    required this.name,
    required this.address,
    required this.lat,
    required this.lng,
    required this.distance,
  });

  /// 카카오 장소 ID
  final String id;

  /// 어떤 교환처로 찾은 매장인지 (스타벅스)
  final String shop;

  /// 매장 이름 (스타벅스 서울역사점)
  final String name;
  final String address;
  final double lat;
  final double lng;

  /// 검색 중심에서 떨어진 거리(m)
  final int distance;
}

/// 카카오 로컬 API의 키워드 장소 검색.
///
/// 이용 정책상 결과를 저장하면 안 된다. 볼 때마다 새로 검색하고 메모리에만 둔다.
/// 화면에는 출처("장소 검색: 카카오맵")를 함께 보여 준다.
class KakaoPlaceApi {
  KakaoPlaceApi({Dio? dio, String? apiKey})
    : _apiKey = apiKey ?? AppEnv.kakaoRestApiKey,
      _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: 'https://dapi.kakao.com',
              connectTimeout: const Duration(seconds: 5),
              receiveTimeout: const Duration(seconds: 5),
            ),
          );

  final Dio _dio;
  final String _apiKey;

  bool get available => _apiKey.isNotEmpty;

  /// 이름이 브랜드와 다르게 등록된 매장 (예: "비비큐 서울시청점")
  static const _aliases = {
    'bbq': ['비비큐'],
  };

  /// [shop] 매장을 (lat, lng)에서 [radius]m 안에서 가까운 순으로 찾는다. 최대 15곳.
  Future<List<NearbyPlace>> searchShop(
    String shop, {
    required double lat,
    required double lng,
    int radius = 1000,
  }) async {
    final res = await _dio.get<Map<String, dynamic>>(
      '/v2/local/search/keyword.json',
      queryParameters: {'query': shop, 'x': lng, 'y': lat, 'radius': radius, 'sort': 'distance', 'size': 15},
      options: Options(headers: {'Authorization': 'KakaoAK $_apiKey'}),
    );
    final docs = (res.data?['documents'] as List? ?? const []).cast<Map<String, dynamic>>();
    return [
      for (final d in docs)
        if (matchesShop(shop, d['place_name'] as String? ?? ''))
          NearbyPlace(
            id: d['id'] as String,
            shop: shop,
            name: d['place_name'] as String,
            address: (d['road_address_name'] as String?)?.isNotEmpty == true
                ? d['road_address_name'] as String
                : d['address_name'] as String? ?? '',
            lat: double.parse(d['y'] as String),
            lng: double.parse(d['x'] as String),
            distance: int.tryParse(d['distance'] as String? ?? '') ?? 0,
          ),
    ];
  }

  /// 키워드 검색은 이름이 비슷한 다른 가게도 섞여 나온다("BBQ" → "화석구이"). 매장 이름에 브랜드가 있는 것만 남긴다.
  static bool matchesShop(String shop, String placeName) {
    String norm(String s) => s.replaceAll(' ', '').toLowerCase();
    final place = norm(placeName);
    final key = norm(shop);
    return place.contains(key) || (_aliases[key] ?? const []).any((a) => place.contains(norm(a)));
  }
}
