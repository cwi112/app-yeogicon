import 'package:get/get.dart';
import 'package:getx_starter_kit/getx_starter_kit.dart';
import 'package:screen_brightness/screen_brightness.dart';
import 'package:yeogicon/features/gifticon/data/models/gifticon.dart';
import 'package:yeogicon/features/gifticon/data/repositories/gifticon_repository.dart';
import 'package:yeogicon/core/ui.dart';
import 'package:yeogicon/shared/feedback/app_confirm_sheet.dart';
import 'package:yeogicon/features/gifticon/presentation/widgets/gifticon_mini_card.dart';
import 'package:yeogicon/shared/feedback/app_toast.dart';

/// 바코드 보기 화면의 상태와 동작
class GifticonDetailViewModel extends BaseViewModel {
  GifticonDetailViewModel(this._repository, this.id);

  final GifticonRepository _repository;
  final String id;

  /// 화면 밝기를 올렸는지. 실패(지원 안 하는 기기 등)하면 안내 문구를 숨긴다.
  final brightened = false.obs;

  /// 바코드를 이만큼 이상 띄웠다가 뒤로 가면 사용했는지 묻는다 (매장에서 보여 줬을 가능성)
  @visibleForTesting
  static Duration askUsedAfter = const Duration(seconds: 5);

  final DateTime _openedAt = DateTime.now();

  /// 한 번 열 때 한 번만 묻는다
  bool _askedUsed = false;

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

  /// 뒤로 가기 (위쪽 버튼, 휴대폰 뒤로 가기, 밀어서 뒤로 가기 모두 여기로 온다)
  ///
  /// 쓸 수 있는 기프티콘의 바코드를 [askUsedAfter] 이상 띄웠다면 나가기 전에 사용했는지 묻는다.
  /// - 사용했어요 → 사용함으로 옮기고 나감
  /// - 아직이요 → 그냥 나감
  /// - 창을 밀어 닫음 → 바코드 화면에 남음 (다시 뒤로 가면 묻지 않고 나감)
  Future<void> onBack() async {
    final g = gifticon;
    final shownLongEnough = DateTime.now().difference(_openedAt) >= askUsedAfter;
    if (g == null || !g.isUsable(today) || !shownLongEnough || _askedUsed) {
      Get.back();
      return;
    }
    _askedUsed = true;
    final used = await AppConfirmSheet.show(
      header: GifticonMiniCard(gifticon: g),
      title: '방금 사용하셨나요?',
      description: '사용했다면 "사용함"으로 옮겨 둘게요.',
      confirmLabel: '사용했어요',
      cancelLabel: '아직이요',
    );
    if (used == true) {
      markUsed();
    } else if (used == false) {
      Get.back();
    }
  }

  void markUsed() {
    _repository.setUsed(id, used: true);
    Get.back();
    AppToast.show('사용함으로 옮겼어요');
  }

  void undoUsed() {
    _repository.setUsed(id, used: false);
    AppToast.show('다시 사용 가능으로 옮겼어요');
  }

  // 원본 이미지는 이미지로 등록하는 기능과 함께 연결한다
  void openImage() => AppToast.show('원본 이미지는 이미지 등록 기능과 함께 열 수 있어요');
}
