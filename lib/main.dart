import 'package:flutter/foundation.dart';
import 'package:getx_starter_kit/getx_starter_kit.dart';
import 'package:yeogicon/app/app.dart';
import 'package:yeogicon/core/config/app_env.dart';
import 'package:yeogicon/core/licenses/asset_licenses.dart';
import 'package:yeogicon/core/ui.dart';

void main() {
  registerAssetLicenses();

  // 모든 Repository가 함께 쓰는 Dio 설정. 주소는 .env의 API_BASE_URL
  // 요청 로그는 개발 중에만 남긴다 (출시 앱에 요청 내용이 찍히지 않게)
  ApiClient.init(baseUrl: AppEnv.apiBaseUrl, enableLog: kDebugMode);

  runApp(const App());
}
