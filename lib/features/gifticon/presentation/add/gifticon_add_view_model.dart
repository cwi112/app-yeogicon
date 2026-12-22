import 'package:get/get.dart';
import 'package:getx_starter_kit/getx_starter_kit.dart';
import 'package:yeogicon/app/routes/app_routes.dart';
import 'package:yeogicon/core/ui.dart';
import 'package:yeogicon/core/utils/date_text.dart';
import 'package:yeogicon/features/gifticon/data/models/gifticon.dart';
import 'package:yeogicon/features/gifticon/data/repositories/gifticon_repository.dart';
import 'package:yeogicon/features/gifticon/presentation/add/brand_suggestions.dart';
import 'package:yeogicon/features/gifticon/presentation/widgets/gifticon_mini_card.dart';
import 'package:yeogicon/shared/feedback/app_confirm_sheet.dart';
import 'package:yeogicon/shared/feedback/app_toast.dart';

/// 꼭 채워야 하는 칸. 화면에 놓인 순서와 같다. (상품명은 선택)
enum AddField {
  shop('교환처를 적어 주세요'),
  expiry('유효기간 마지막 날을 골라 주세요'),
  barcode('바코드 번호를 적어 주세요');

  const AddField(this.emptyMessage);
  final String emptyMessage;
}

/// 기프티콘 추가 화면의 상태와 동작
///
/// 지금은 직접 입력만 된다. 이미지 고르기·자동 인식은 다음 단계에서 [pickImage]에 연결한다.
class GifticonAddViewModel extends BaseViewModel {
  GifticonAddViewModel(this._repository);

  final GifticonRepository _repository;

  static const shopMaxLength = 30;
  static const nameMaxLength = 50;

  /// 이보다 짧은 바코드 번호는 잘못 적었을 수 있어 한 번 묻는다
  static const _barcodeUsualLength = 8;

  final name = TextEditingController();
  final shop = TextEditingController();
  final barcode = TextEditingController();
  final shopFocus = FocusNode();
  final nameFocus = FocusNode();
  final barcodeFocus = FocusNode();
  final expiresAt = Rxn<DateTime>();

  /// 저장을 눌렀을 때 비어 있던 칸. 그 칸을 채우면 바로 사라진다
  final invalid = <AddField>{}.obs;

  /// 필수 칸이 다 찼는지 (저장 버튼 진하기)
  final canSave = false.obs;

  /// 교환처를 쓰는 동안 아래에 보여 줄 브랜드 이름
  final suggestions = <String>[].obs;

  DateTime get today => _repository.today;

  @override
  void onInit() {
    super.onInit();
    shop.addListener(_onChanged);
    barcode.addListener(_onChanged);
    shopFocus.addListener(_updateSuggestions);
  }

  void pickImage() => AppToast.show('이미지로 등록하기는 다음 단계에서 연결돼요');

  void setExpiry(DateTime? date) {
    if (date == null) return;
    expiresAt.value = date;
    _onChanged();
  }

  void pickSuggestion(String brand) {
    shop.text = brand;
    nameFocus.requestFocus();
  }

  Set<AddField> get _empty => {
    if (shop.text.trim().isEmpty) AddField.shop,
    if (expiresAt.value == null) AddField.expiry,
    if (barcode.text.trim().isEmpty) AddField.barcode,
  };

  void _onChanged() {
    final empty = _empty;
    invalid.removeWhere((f) => !empty.contains(f));
    canSave.value = empty.isEmpty;
    _updateSuggestions();
  }

  void _updateSuggestions() => suggestions.assignAll(shopFocus.hasFocus ? BrandSuggestions.of(shop.text) : const []);

  bool _saving = false;

  Future<void> save() async {
    if (_saving) return; // 두 번 빠르게 눌러도 한 번만
    _saving = true;
    try {
      await _save();
    } finally {
      _saving = false;
    }
  }

  Future<void> _save() async {
    final empty = _empty;
    invalid.assignAll(empty);
    final expiry = expiresAt.value;
    if (empty.isNotEmpty || expiry == null) {
      _focusOn(AddField.values.firstWhere(empty.contains));
      return;
    }
    FocusManager.instance.primaryFocus?.unfocus();

    final existing = _repository.findByBarcode(barcode.text);
    if (existing != null) return _showDuplicate(existing);
    if (!await _confirmUnusual(expiry)) return;

    final brand = shop.text.trim();
    final product = name.text.trim();
    try {
      await _repository.add(
        shop: brand,
        name: product.isEmpty ? '$brand 기프티콘' : product,
        barcode: barcode.text,
        expiresAt: expiry,
      );
    } on DuplicateBarcodeException catch (e) {
      return _showDuplicate(e.existing);
    } catch (e) {
      logger.e('기프티콘 저장 실패', error: e);
      AppToast.show('저장하지 못했어요. 다시 눌러 주세요');
      return;
    }
    Get.back();
    AppToast.show('기프티콘을 저장했어요');
  }

  void _focusOn(AddField field) {
    switch (field) {
      case AddField.shop:
        shopFocus.requestFocus();
      case AddField.barcode:
        barcodeFocus.requestFocus();
      case AddField.expiry: // 누르는 칸이라 커서가 없다. 키보드만 내려 안내가 보이게
        FocusManager.instance.primaryFocus?.unfocus();
    }
  }

  /// 틀리지는 않았지만 잘못 적었을 수 있는 값은 한 번 묻는다. 저장해도 되면 true
  Future<bool> _confirmUnusual(DateTime expiry) async {
    if (GifticonRepository.normalizeBarcode(barcode.text).length < _barcodeUsualLength) {
      final ok = await AppConfirmSheet.show(
        title: '바코드 번호가 짧아요',
        description: '${barcode.text}\n빠진 숫자가 없는지 확인해 주세요.',
        confirmLabel: '이대로 저장',
        cancelLabel: '고칠게요',
      );
      if (ok != true) return false;
    }
    if (DateText.daysBetween(today, expiry) < 0) {
      final ok = await AppConfirmSheet.show(
        title: '이미 기간이 지났어요',
        description: '${DateText.yearMonthDay(expiry)}까지예요. 저장하면 "만료"에 들어가요.',
        confirmLabel: '그래도 저장',
        cancelLabel: '고칠게요',
      );
      if (ok != true) return false;
    }
    return true;
  }

  /// 같은 바코드는 저장하지 않는다. 이미 등록된 것을 보여 주고, 원하면 그 바코드 화면으로 간다
  Future<void> _showDuplicate(Gifticon existing) async {
    final open = await AppConfirmSheet.show(
      header: GifticonMiniCard(
        gifticon: existing,
        caption: '${existing.shop} · ${DateText.monthDayOrYear(existing.registeredAt, today)} 등록',
      ),
      title: '이미 등록된 기프티콘이에요',
      description: '바코드 번호가 같아요. 같은 쿠폰은 한 번만 등록할 수 있어요.',
      confirmLabel: '등록된 것 보기',
      cancelLabel: '닫기',
    );
    if (open == true) await Get.offNamed(Routes.gifticonDetail, arguments: existing.id);
  }

  @override
  void onClose() {
    for (final c in [name, shop, barcode]) {
      c.dispose();
    }
    for (final f in [shopFocus, nameFocus, barcodeFocus]) {
      f.dispose();
    }
    super.onClose();
  }
}
