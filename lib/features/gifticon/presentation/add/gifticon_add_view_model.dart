import 'dart:io';

import 'package:get/get.dart';
import 'package:getx_starter_kit/getx_starter_kit.dart';
import 'package:image_picker/image_picker.dart';
import 'package:yeogicon/app/routes/app_routes.dart';
import 'package:yeogicon/core/ui.dart';
import 'package:yeogicon/core/utils/date_text.dart';
import 'package:yeogicon/features/alerts/presentation/alert_permission.dart';
import 'package:yeogicon/features/gifticon/data/models/gifticon.dart';
import 'package:yeogicon/features/gifticon/data/repositories/gifticon_repository.dart';
import 'package:yeogicon/features/gifticon/data/scan/gifticon_parser.dart';
import 'package:yeogicon/features/gifticon/data/scan/image_reader.dart';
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

/// 입력 네 칸. 순서대로 1~4번이고, 원본 이미지 위의 번호 상자와 짝이 된다
enum FormSlot {
  shop,
  name,
  expiry,
  barcode;

  int get number => index + 1;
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
/// 이미지를 고르면([pickImage]) 읽은 값으로 칸을 채우고, 사용자가 원본과 비교한 뒤 저장한다.
class GifticonAddViewModel extends BaseViewModel {
  GifticonAddViewModel(
    this._repository, {
    String? editId,
    this._reader = const ImageReader(),
    Future<String?> Function()? pickFile,
  }) : _pickFile = pickFile ?? _pickFromGallery,
       original = editId == null ? null : _repository.find(editId);

  final GifticonRepository _repository;
  final ImageReader _reader;
  final Future<String?> Function() _pickFile;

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

  /// 원본 이미지. 고르기 전이거나 직접 입력한 것이면 없음
  final image = Rxn<File>();

  /// 이미지를 읽는 중
  final reading = false.obs;

  /// 읽은 값이 원본의 어디에 있었는지 (0~1). 칸마다 하나
  final marks = <FormSlot, Rect>{}.obs;

  /// 한 번 더 봐 달라는 노란 안내. 그 칸을 고치면 사라진다
  final notes = <FormSlot, String>{}.obs;

  /// 지금 보고 있는 칸. 원본에서 그 자리를 확대한다
  final active = Rxn<FormSlot>();

  /// 고른 이미지의 보관함 속 이름 (아직 저장 전)
  String? _pickedImage;

  /// 이미지에서 읽은 바코드 원래 값과 형식. 칸에는 숫자·영문만 보여 따로 기억한다
  ({String value, BarcodeFormat format})? _readBarcode;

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
      image.value = _repository.imageOf(g);
    }
    for (final (focus, slot) in [
      (shopFocus, FormSlot.shop),
      (nameFocus, FormSlot.name),
      (barcodeFocus, FormSlot.barcode),
    ]) {
      focus.addListener(() {
        if (focus.hasFocus) {
          active.value = slot;
        } else if (active.value == slot) {
          active.value = null;
        }
      });
    }
    for (final (field, slot) in [(shop, FormSlot.shop), (name, FormSlot.name), (barcode, FormSlot.barcode)]) {
      var before = field.text;
      field.addListener(() {
        if (field.text == before) return; // 커서만 옮긴 것
        before = field.text;
        notes.remove(slot);
      });
    }
    shop.addListener(_onChanged);
    barcode.addListener(_onChanged);
    shopFocus.addListener(_updateSuggestions);
  }

  /// 상품명을 비웠을 때 붙는 이름
  static String _autoName(String shop) => '$shop 기프티콘';

  static Future<String?> _pickFromGallery() async {
    // 위치 같은 사진 부가 정보는 받지 않는다. 그래야 아이폰이 사진 권한을 묻지 않는다
    final file = await ImagePicker().pickImage(source: ImageSource.gallery, requestFullMetadata: false);
    return file?.path;
  }

  bool _picking = false;

  /// 갤러리에서 이미지를 골라 앱 폴더에 복사하고, 읽은 값으로 칸을 채운다
  Future<void> pickImage() async {
    final images = _repository.images;
    if (_picking || images == null) return;
    _picking = true;
    String? added;
    try {
      FocusManager.instance.primaryFocus?.unfocus();
      final path = await _pickFile();
      if (path == null || isClosed) return; // 고르지 않고 닫음
      reading.value = true;
      added = await images.add(path);
      final file = images.file(added);
      final result = await _reader.read(file.path);
      if (isClosed) return;
      _fill(GifticonParser(result, today: today).parse());
      final old = _pickedImage;
      _pickedImage = added;
      added = null;
      image.value = file;
      if (old != null) await images.remove(old);
    } on ImageOpenException {
      AppToast.show('이미지를 열 수 없어요. 다른 이미지를 골라 주세요');
    } catch (e) {
      logger.e('이미지 읽기 실패', error: e);
      AppToast.show('이미지를 읽지 못했어요. 다시 골라 주세요');
    } finally {
      // 쓰지 않게 된 복사본은 지운다
      if (added != null) await images.remove(added);
      _picking = false;
      if (!isClosed) reading.value = false;
    }
  }

  void _fill(ParsedGifticon p) {
    // 다른 이미지로 바꾸면 앞 이미지에서 읽은 값은 비운다. 직접 적은 값 위에 처음 고른 것이면 못 읽은 칸은 그대로 둔다
    if (_pickedImage != null) {
      for (final c in [shop, name, barcode]) {
        c.clear();
      }
      expiresAt.value = null;
    }
    _readBarcode = null;
    final code = p.barcode;
    if (code != null) {
      _readBarcode = (value: GifticonRepository.normalizeBarcode(code.value), format: p.format);
      barcode.text = BarcodeInputFormatter.format(BarcodeInputFormatter.clean(code.value));
    }
    if (p.shop != null) shop.text = _cut(p.shop!.value, shopMaxLength);
    if (p.name != null) name.text = _cut(p.name!.value, nameMaxLength);
    if (p.expiry != null) expiresAt.value = p.expiry!.value;

    final found = {
      FormSlot.shop: p.shop,
      FormSlot.name: p.name,
      FormSlot.expiry: p.expiry,
      FormSlot.barcode: p.barcode,
    };
    marks.assignAll({for (final MapEntry(:key, :value) in found.entries) key: ?value?.box});
    notes.assignAll({for (final MapEntry(:key, :value) in found.entries) key: ?value?.note});
    _onChanged();
    invalid.assignAll(_empty); // 못 읽은 칸을 바로 알려 준다
    if (p.isEmpty) AppToast.show('기프티콘 내용을 찾지 못했어요. 직접 채워 주세요');
  }

  static String _cut(String s, int max) => s.length > max ? s.substring(0, max) : s;

  /// 저장할 번호와 형식. 읽은 뒤 고치지 않았으면 읽은 그대로, 직접 적었으면 Code128
  ({String value, BarcodeFormat format}) get _barcodeToSave {
    final typed = BarcodeInputFormatter.clean(barcode.text);
    final read = _readBarcode;
    if (read != null && BarcodeInputFormatter.clean(read.value) == typed) return read;
    final g = original;
    if (g != null && BarcodeInputFormatter.clean(g.barcode) == typed) {
      return (value: g.barcode, format: g.barcodeFormat);
    }
    // 번호를 고쳤으면 이미지에서 읽은 형식을 더는 믿을 수 없다 (EAN-13은 아무 번호나 못 그림)
    return (value: typed, format: BarcodeFormat.code128);
  }

  void setExpiry(DateTime? date) {
    if (date == null) return;
    expiresAt.value = date;
    notes.remove(FormSlot.expiry);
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
    if (_saving || reading.value) return; // 두 번 빠르게 눌러도 한 번만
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

    final code = _barcodeToSave;
    final existing = _repository.findByBarcode(code.value, exceptId: original?.id);
    if (existing != null) return _showDuplicate(existing);
    if (!await _confirmUnusual(expiry)) return;

    final brand = shop.text.trim();
    final product = name.text.trim();
    Gifticon? added;
    try {
      final title = product.isEmpty ? _autoName(brand) : product;
      final g = original;
      if (g == null) {
        added = await _repository.add(
          shop: brand,
          name: title,
          barcode: code.value,
          barcodeFormat: code.format,
          expiresAt: expiry,
          imagePath: _pickedImage,
        );
        _pickedImage = null; // 이제 저장된 기프티콘의 이미지라 화면이 닫혀도 지우지 않는다
      } else {
        await _repository.update(
          g.copyWith(
            shop: brand,
            name: title,
            barcode: code.value,
            barcodeFormat: code.format,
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
    if (added != null) {
      await Future<void>.delayed(Duration.zero); // 닫히는 중에는 새 창을 띄울 수 없어 한 박자 쉰다
      if (await AlertPermission.askAfterSave(added)) return;
    }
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
      BarcodeInputFormatter.clean(barcode.text) != BarcodeInputFormatter.clean(original?.barcode ?? '');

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
    final unsaved = _pickedImage;
    if (unsaved != null) _repository.images?.remove(unsaved);
    for (final c in [name, shop, barcode]) {
      c.dispose();
    }
    for (final f in [shopFocus, nameFocus, barcodeFocus]) {
      f.dispose();
    }
    super.onClose();
  }
}
