import 'package:get/get.dart';
import 'package:getx_starter_kit/getx_starter_kit.dart';
import 'package:yeogicon/app/shell/shell_view_model.dart';
import 'package:yeogicon/features/gifticon/data/repositories/gifticon_repository.dart';
import 'package:yeogicon/features/gifticon/presentation/list/gifticon_list_view_model.dart';
import 'package:yeogicon/features/nearby/data/kakao_place_api.dart';
import 'package:yeogicon/features/nearby/presentation/nearby_view_model.dart';
import 'package:yeogicon/features/settings/presentation/settings_view_model.dart';

/// 첫 화면과 그 안의 탭 세 개의 ViewModel을 등록한다.
class ShellBinding extends BaseBinding {
  @override
  void dependencies() {
    lazy(() => ShellViewModel());
    lazy(() => GifticonListViewModel(Get.find<GifticonRepository>()));
    lazy(() => NearbyViewModel(Get.find<ShellViewModel>().index, Get.find<GifticonRepository>(), KakaoPlaceApi()));
    lazy(() => SettingsViewModel(Get.find<GifticonRepository>()));
  }
}
