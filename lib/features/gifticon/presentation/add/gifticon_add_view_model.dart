import 'package:get/get.dart';
import 'package:getx_starter_kit/getx_starter_kit.dart';
import 'package:yeogicon/core/ui.dart';
import 'package:yeogicon/features/gifticon/data/repositories/gifticon_repository.dart';
import 'package:yeogicon/shared/feedback/app_toast.dart';

/// 기프티콘 추가 화면의 상태와 동작
///
/// 지금은 직접 입력만 된다. 이미지 고르기·자동 인식은 다음 단계에서 [pickImage]에 연결한다.
class GifticonAddViewModel extends BaseViewModel {
  GifticonAddViewModel(this._repository);

  final GifticonRepository _repository;

  final name = TextEditingController();
  final shop = TextEditingController();
  final barcode = TextEditingController();
  final expiresAt = Rxn<DateTime>();

  /// 저장을 눌렀는데 빠진 칸이 있을 때의 안내
  final error = ''.obs;

  DateTime get today => _repository.today;

  void pickImage() => AppToast.show('이미지로 등록하기는 다음 단계에서 연결돼요');

  void setExpiry(DateTime? date) {
    if (date == null) return;
    expiresAt.value = date;
    error.value = '';
  }

  bool _saving = false;

  Future<void> save() async {
    if (_saving) return; // 두 번 빠르게 눌러도 한 번만
    final expiry = expiresAt.value;
    final missing = <String>[
      if (shop.text.trim().isEmpty) '교환처',
      if (name.text.trim().isEmpty) '상품명',
      if (expiry == null) '유효기간',
      if (barcode.text.trim().isEmpty) '바코드 번호',
    ];
    if (missing.isNotEmpty || expiry == null) {
      error.value = '비어 있는 칸을 채워 주세요: ${missing.join(', ')}';
      return;
    }
    _saving = true;
    try {
      await _repository.add(shop: shop.text.trim(), name: name.text.trim(), barcode: barcode.text, expiresAt: expiry);
    } on DuplicateBarcodeException {
      error.value = '이미 등록된 기프티콘이에요. 같은 바코드 번호는 한 번만 등록할 수 있어요';
      return;
    } catch (_) {
      error.value = '저장하지 못했어요. 다시 눌러 주세요';
      return;
    } finally {
      _saving = false;
    }
    Get.back();
    AppToast.show('기프티콘을 저장했어요');
  }

  @override
  void onClose() {
    name.dispose();
    shop.dispose();
    barcode.dispose();
    super.onClose();
  }
}
