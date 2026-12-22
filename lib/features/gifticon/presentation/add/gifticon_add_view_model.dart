import 'package:get/get.dart';
import 'package:getx_starter_kit/getx_starter_kit.dart';
import 'package:yeogicon/app/routes/app_routes.dart';
import 'package:yeogicon/core/ui.dart';
import 'package:yeogicon/core/utils/date_text.dart';
import 'package:yeogicon/features/gifticon/data/models/gifticon.dart';
import 'package:yeogicon/features/gifticon/data/repositories/gifticon_repository.dart';
import 'package:yeogicon/features/gifticon/presentation/add/barcode_input_formatter.dart';
import 'package:yeogicon/features/gifticon/presentation/add/brand_suggestions.dart';
import 'package:yeogicon/features/gifticon/presentation/widgets/brand_icons.dart';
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

/// 수정 화면을 닫을 때 바코드 화면에 알려 주는 것. 그냥 닫거나 고쳐서 저장했으면 null
sealed class GifticonEditResult {
  const GifticonEditResult();
}

/// 삭제하기로 했다. 지우는 일은 바코드 화면이 닫히면서 한다 (지워진 화면이 잠깐 보이지 않게)
class GifticonDeleteRequested extends GifticonEditResult {
  const GifticonDeleteRequested();
}

/// 바코드가 겹친 다른 기프티콘을 보기로 했다
class GifticonShowOther extends GifticonEditResult {
  const GifticonShowOther(this.id);
  final String id;
}

/// 기프티콘 추가·수정 화면의 상태와 동작. [editId]가 있으면 그 기프티콘을 고친다
///
/// 지금은 직접 입력만 된다. 이미지 고르기·자동 인식은 다음 단계에서 [pickImage]에 연결한다.
class GifticonAddViewModel extends BaseViewModel {
  GifticonAddViewModel(this._repository, {String? editId})
    : original = editId == null ? null : _repository.find(editId);

  final GifticonRepository _repository;

  /// 고치기 전 기프티콘. 새로 추가할 때는 없음
  final Gifticon? original;

  bool get isEditing => original != null;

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
    final g = original;
    if (g != null) {
      shop.text = g.shop;
      name.text = g.name == _autoName(g.shop) ? '' : g.name; // 자동 이름은 비워 둬야 교환처를 바꿀 때 따라 바뀐다
      barcode.text = BarcodeInputFormatter.format(g.barcode);
      expiresAt.value = g.expiresAt;
      canSave.value = true;
    }
    shop.addListener(_onChanged);
    barcode.addListener(_onChanged);
    shopFocus.addListener(_updateSuggestions);
  }

  /// 상품명을 비웠을 때 붙는 이름
  static String _autoName(String shop) => '$shop 기프티콘';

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

    final existing = _repository.findByBarcode(barcode.text, exceptId: original?.id);
    if (existing != null) return _showDuplicate(existing);
    if (!await _confirmUnusual(expiry)) return;

    final brand = shop.text.trim();
    final product = name.text.trim();
    try {
      final title = product.isEmpty ? _autoName(brand) : product;
      final g = original;
      if (g == null) {
        await _repository.add(shop: brand, name: title, barcode: barcode.text, expiresAt: expiry);
      } else {
        await _repository.update(
          g.copyWith(
            shop: brand,
            name: title,
            barcode: barcode.text,
            // 번호를 고쳤으면 이미지에서 읽은 형식을 더는 믿을 수 없다 (EAN-13은 아무 번호나 못 그림)
            barcodeFormat: _barcodeChanged ? BarcodeFormat.code128 : null,
            expiresAt: expiry,
            category: brand == g.shop ? null : BrandIcons.categoryOf(brand),
          ),
        );
      }
    } on DuplicateBarcodeException catch (e) {
      return _showDuplicate(e.existing);
    } catch (e) {
      logger.e('기프티콘 저장 실패', error: e);
      AppToast.show('저장하지 못했어요. 다시 눌러 주세요');
      return;
    }
    Get.back();
    AppToast.show(isEditing ? '고친 내용을 저장했어요' : '기프티콘을 저장했어요');
  }

  Future<void> delete() async {
    final g = original;
    if (g == null) return;
    FocusManager.instance.primaryFocus?.unfocus();
    final ok = await AppConfirmSheet.show(
      header: GifticonMiniCard(gifticon: g),
      title: '이 기프티콘을 삭제할까요?',
      description: '삭제하면 되돌릴 수 없어요.',
      confirmLabel: '삭제',
      cancelLabel: '취소',
    );
    if (ok == true) Get.back<GifticonEditResult>(result: const GifticonDeleteRequested());
  }

  bool get _barcodeChanged =>
      GifticonRepository.normalizeBarcode(barcode.text) != GifticonRepository.normalizeBarcode(original?.barcode ?? '');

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
  /// 수정할 때는 바꾼 칸만 묻는다 (이미 확인하고 저장한 값이라)
  Future<bool> _confirmUnusual(DateTime expiry) async {
    if (_barcodeChanged && GifticonRepository.normalizeBarcode(barcode.text).length < _barcodeUsualLength) {
      final ok = await AppConfirmSheet.show(
        title: '바코드 번호가 짧아요',
        description: '${barcode.text}\n빠진 숫자가 없는지 확인해 주세요.',
        confirmLabel: '이대로 저장',
        cancelLabel: '고칠게요',
      );
      if (ok != true) return false;
    }
    if (expiry != original?.expiresAt && DateText.daysBetween(today, expiry) < 0) {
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
    if (open != true) return;
    if (isEditing) {
      Get.back<GifticonEditResult>(result: GifticonShowOther(existing.id)); // 아래에 있는 바코드 화면이 바꿔 보여 준다
    } else {
      await Get.offNamed(Routes.gifticonDetail, arguments: existing.id);
    }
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
