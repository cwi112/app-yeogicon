import 'package:get/get.dart';
import 'package:getx_starter_kit/getx_starter_kit.dart';
import 'package:screen_brightness/screen_brightness.dart';
import 'package:yeogicon/features/gifticon/data/models/gifticon.dart';
import 'package:yeogicon/features/gifticon/data/repositories/gifticon_repository.dart';
import 'package:yeogicon/shared/feedback/app_toast.dart';

/// 바코드 보기 화면의 상태와 동작
class GifticonDetailViewModel extends BaseViewModel {
  GifticonDetailViewModel(this._repository, this.id);

  final GifticonRepository _repository;
  final String id;

  /// 화면 밝기를 올렸는지. 실패(지원 안 하는 기기 등)하면 안내 문구를 숨긴다.
  final brightened = false.obs;

  Gifticon? get gifticon => _repository.find(id);

  DateTime get today => _repository.today;

  @override
  void onReady() {
    super.onReady();
    if (gifticon?.isUsable(today) ?? false) _setBrightness(max: true);
  }

  @override
  void onClose() {
    if (brightened.value) _setBrightness(max: false);
    super.onClose();
  }

  Future<void> _setBrightness({required bool max}) async {
    try {
      if (max) {
        await ScreenBrightness.instance.setApplicationScreenBrightness(1);
        brightened.value = true;
      } else {
        await ScreenBrightness.instance.resetApplicationScreenBrightness();
      }
    } catch (e) {
      logger.w('화면 밝기 변경 실패', error: e);
    }
  }

  void markUsed() {
    _repository.setUsed(id, used: true);
    Get.back();
    AppToast.show('사용함으로 옮겼어요');
  }

  void undoUsed() {
    _repository.setUsed(id, used: false);
    AppToast.show('다시 쓸 수 있음으로 옮겼어요');
  }

  // 원본 이미지는 이미지로 등록하는 기능과 함께 연결한다
  void openImage() => AppToast.show('원본 이미지는 이미지 등록 기능과 함께 열 수 있어요');
}
