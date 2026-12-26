import 'dart:async';
import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:flutter_naver_map/flutter_naver_map.dart';
import 'package:get/get.dart';
import 'package:getx_starter_kit/getx_starter_kit.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yeogicon/app/app.dart';
import 'package:yeogicon/core/config/app_env.dart';
import 'package:yeogicon/core/database/app_database.dart';
import 'package:yeogicon/core/licenses/asset_licenses.dart';
import 'package:yeogicon/core/ui.dart';
import 'package:yeogicon/features/alerts/data/alert_phone.dart';
import 'package:yeogicon/features/gifticon/data/repositories/gifticon_repository.dart';
import 'package:yeogicon/features/gifticon/data/scan/gifticon_images.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  registerAssetLicenses();

  // 모든 Repository가 함께 쓰는 Dio 설정. 주소는 .env의 API_BASE_URL
  // 요청 로그는 개발 중에만 남긴다 (출시 앱에 요청 내용이 찍히지 않게)
  ApiClient.init(baseUrl: AppEnv.apiBaseUrl, enableLog: kDebugMode);

  // 네이버 지도. 키가 없으면(로컬 .env 누락) 주변 매장 탭이 안내 문구만 보여 준다.
  if (AppEnv.naverMapClientId.isNotEmpty) {
    await FlutterNaverMap().init(
      clientId: AppEnv.naverMapClientId,
      onAuthFailed: (e) => log('네이버 지도 인증 실패: $e', name: 'NaverMap'),
    );
  }

  // 설정 값 저장소 (휴대폰 안). 앱이 켜지기 전에 열어 두고 AppBinding의 AppSettings가 쓴다
  Get.put(await SharedPreferences.getInstance(), permanent: true);

  // 기프티콘 저장소 (휴대폰 안 데이터베이스). 첫 화면부터 목록이 보이게 먼저 읽어 둔다
  final db = Get.put(AppDatabase(), permanent: true);
  final gifticons = GifticonRepository(db, images: await GifticonImages.open());
  await gifticons.load();
  // 첫 화면을 늦추지 않게 기다리지 않는다
  unawaited(gifticons.removeUnusedImages().catchError((Object e) => log('이미지 정리 실패: $e')));
  if (AppEnv.sampleData) await gifticons.seedSamples();
  Get.put(gifticons, permanent: true);

  // 만료 알림을 예약할 휴대폰 기능. AppBinding의 AlertCenter가 쓴다
  Get.put<AlertPhone>(LocalAlertPhone(), permanent: true);

  runApp(const App());
}
