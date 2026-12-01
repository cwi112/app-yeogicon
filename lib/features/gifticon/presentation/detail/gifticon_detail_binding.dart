import 'package:get/get.dart';
import 'package:getx_starter_kit/getx_starter_kit.dart';
import 'package:yeogicon/features/gifticon/data/repositories/gifticon_repository.dart';
import 'package:yeogicon/features/gifticon/presentation/detail/gifticon_detail_view_model.dart';

class GifticonDetailBinding extends BaseBinding {
  @override
  void dependencies() {
    lazy(() => GifticonDetailViewModel(Get.find<GifticonRepository>(), Get.arguments as String));
  }
}
