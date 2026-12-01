import 'package:get/get.dart';
import 'package:getx_starter_kit/getx_starter_kit.dart';
import 'package:yeogicon/features/gifticon/data/repositories/gifticon_repository.dart';
import 'package:yeogicon/features/gifticon/presentation/add/gifticon_add_view_model.dart';

class GifticonAddBinding extends BaseBinding {
  @override
  void dependencies() {
    lazy(() => GifticonAddViewModel(Get.find<GifticonRepository>()));
  }
}
