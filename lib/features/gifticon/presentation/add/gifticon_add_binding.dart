import 'package:get/get.dart';
import 'package:getx_starter_kit/getx_starter_kit.dart';
import 'package:yeogicon/features/gifticon/data/repositories/gifticon_repository.dart';
import 'package:yeogicon/features/gifticon/presentation/add/gifticon_add_view_model.dart';

class GifticonAddBinding extends BaseBinding {
  @override
  void dependencies() {
    // 수정 화면으로 열면 기프티콘 id가 온다. 추가 화면이면 없음
    lazy(() => GifticonAddViewModel(Get.find<GifticonRepository>(), editId: Get.arguments as String?));
  }
}
