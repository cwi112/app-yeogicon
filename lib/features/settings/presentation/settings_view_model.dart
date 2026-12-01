import 'package:get/get.dart';
import 'package:getx_starter_kit/getx_starter_kit.dart';
import 'package:yeogicon/core/ui.dart';

/// 설정 탭의 상태와 동작
class SettingsViewModel extends BaseViewModel {
  void openLicenses() => showLicensePage(context: Get.context!, applicationName: '여기콘');
}
