import 'package:get/get.dart';
import 'package:getx_starter_kit/getx_starter_kit.dart';
import 'package:yeogicon/features/alerts/data/alert_center.dart';
import 'package:yeogicon/features/alerts/presentation/alerts_view_model.dart';
import 'package:yeogicon/features/gifticon/data/repositories/gifticon_repository.dart';

class AlertsBinding extends BaseBinding {
  @override
  void dependencies() {
    lazy(() => AlertsViewModel(Get.find<AlertCenter>(), Get.find<GifticonRepository>()));
  }
}
