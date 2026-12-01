import 'package:getx_starter_kit/getx_starter_kit.dart';
import 'package:yeogicon/features/gifticon/data/repositories/gifticon_repository.dart';

/// 앱이 켜질 때 한 번 등록하고 앱이 끝날 때까지 쓰는 것들 (여러 화면이 함께 쓰는 저장소)
class AppBinding extends BaseBinding {
  @override
  void dependencies() {
    put(GifticonRepository()..seedSamples(), permanent: true);
  }
}
