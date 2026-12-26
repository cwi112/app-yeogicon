import 'dart:io';

import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:getx_starter_kit/getx_starter_kit.dart';
import 'package:screen_brightness/screen_brightness.dart';
import 'package:yeogicon/features/gifticon/data/models/gifticon.dart';
import 'package:yeogicon/features/gifticon/data/repositories/gifticon_repository.dart';
import 'package:yeogicon/features/gifticon/data/scan/barcode_drawing.dart';
import 'package:yeogicon/features/gifticon/data/scan/image_reader.dart';
import 'package:yeogicon/features/settings/data/app_settings.dart';
import 'package:yeogicon/app/routes/app_routes.dart';
import 'package:yeogicon/app/shell/shell_view_model.dart';
import 'package:yeogicon/core/ui.dart';
import 'package:yeogicon/features/gifticon/presentation/add/gifticon_add_view_model.dart';
import 'package:yeogicon/features/nearby/presentation/nearby_view_model.dart';
import 'package:yeogicon/shared/feedback/app_confirm_sheet.dart';
import 'package:yeogicon/features/gifticon/presentation/widgets/gifticon_mini_card.dart';
import 'package:yeogicon/shared/feedback/app_toast.dart';

/// 바코드 보기 화면의 상태와 동작
class GifticonDetailViewModel extends BaseViewModel {
  GifticonDetailViewModel(this._repository, String id, {this._reader = const ImageReader()}) : _id = id.obs;

  final GifticonRepository _repository;
  final ImageReader _reader;
  final RxString _id;

  /// 보고 있는 기프티콘. 수정하다 겹친 다른 기프티콘을 보기로 하면 바뀐다
  String get id => _id.value;

  /// 삭제한 기프티콘의 마지막 모습. 화면이 닫히는 동안 "찾을 수 없어요"가 잠깐 보이지 않게
  Gifticon? _deleted;

  /// 화면 밝기를 올렸는지. 실패(지원 안 하는 기기 등)하면 안내 문구를 숨긴다.
  final brightened = false.obs;

  /// 바코드를 이만큼 이상 띄웠다가 뒤로 가면 사용했는지 묻는다 (매장에서 보여 줬을 가능성)
  @visibleForTesting
  static Duration askUsedAfter = const Duration(seconds: 5);

  DateTime _openedAt = DateTime.now();

  /// 한 번 열 때 한 번만 묻는다
  bool _askedUsed = false;

  Gifticon? get gifticon => _repository.find(id) ?? _deleted;

  DateTime get today => _repository.today;

  @override
  void onReady() {
    super.onReady();
    _brightenIfNeeded();
    _checkBarcode();
  }

  void _brightenIfNeeded() {
    // 설정에서 "화면 밝게"를 끄면 밝기를 그대로 둔다
    final brighten = Get.find<AppSettings>().brightenBarcode.value;
    if (brighten && (gifticon?.isUsable(today) ?? false)) _setBrightness(max: true);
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

  /// 위쪽 뒤로 버튼. 휴대폰 뒤로 가기·밀어서 뒤로 가기와 똑같이 그냥 닫는다.
  void onBack() => Get.back();

  /// 화면이 닫힌 뒤 (위쪽 버튼, 휴대폰 뒤로 가기, 밀어서 뒤로 가기 모두 여기로 온다)
  ///
  /// 쓸 수 있는 기프티콘의 바코드를 [askUsedAfter] 이상 띄웠다면, 목록으로 돌아온 다음 사용했는지 묻는다.
  /// 닫히기 전에 묻으면 화면이 뒤로 가기를 막아야 해서 아이폰의 밀어서 뒤로 가기가 안 된다.
  /// - 사용했어요 → 사용함으로 옮김
  /// - 아직이요 · 창을 밀어 닫음 → 그대로
  Future<void> onPopped() async {
    final g = gifticon;
    final shownLongEnough = DateTime.now().difference(_openedAt) >= askUsedAfter;
    if (g == null || !g.isUsable(today) || !shownLongEnough || _askedUsed) return;
    _askedUsed = true;
    // 닫히는 중에는 새 창을 띄울 수 없어 한 박자 쉰다
    await Future<void>.delayed(Duration.zero);
    final used = await AppConfirmSheet.show(
      header: GifticonMiniCard(gifticon: g),
      title: '방금 사용하셨나요?',
      description: '사용했다면 "사용함"으로 옮겨 둘게요.',
      confirmLabel: '사용했어요',
      cancelLabel: '아직이요',
    );
    if (used == true) {
      _repository.setUsed(id, used: true);
      AppToast.show('사용함으로 옮겼어요');
    }
  }

  /// 이 화면을 띄워 둔 채 다른 기프티콘의 알림을 눌렀을 때 바꿔 보여 준다
  void show(String id) {
    if (id == _id.value) return;
    _id.value = id;
    _openedAt = DateTime.now();
    _askedUsed = false;
    showOriginal.value = false;
    _checkBarcode();
    _brightenIfNeeded();
  }

  /// 수정 화면을 연다. 삭제하거나 다른 기프티콘을 보기로 하고 돌아오면 여기서 처리한다
  Future<void> openEdit() async {
    if (gifticon == null) return;
    final result = await Get.toNamed(Routes.gifticonEdit, arguments: id);
    _openedAt = DateTime.now(); // 고치는 동안은 매장에서 보여 준 시간이 아니다
    switch (result) {
      case GifticonDeleteRequested():
        return _delete();
      case GifticonShowOther(id: final other):
        _id.value = other;
        showOriginal.value = false;
    }
    _checkBarcode(); // 번호가 바뀌었을 수 있다
    _brightenIfNeeded(); // 날짜를 고쳐 다시 쓸 수 있게 됐을 수도 있다
  }

  Future<void> _delete() async {
    _askedUsed = true;
    _deleted = gifticon;
    try {
      await _repository.delete(id);
    } catch (e) {
      logger.e('기프티콘 삭제 실패', error: e);
      _askedUsed = false;
      AppToast.show('삭제하지 못했어요. 다시 해 주세요');
      return;
    }
    Get.back();
    AppToast.show('기프티콘을 삭제했어요');
  }

  void markUsed() {
    _askedUsed = true;
    _repository.setUsed(id, used: true);
    Get.back();
    AppToast.show('사용함으로 옮겼어요');
  }

  /// 근처 매장: 주변 매장 탭으로 가서 이 브랜드 매장만 보여 준다.
  /// 바코드 화면 위에 다른 화면이 몇 겹 쌓여 있어도 첫 화면까지 닫고 간다.
  void openNearby() {
    _askedUsed = true; // 지도로 가는 건 아직 안 썼다는 뜻이라 묻지 않는다
    final shop = gifticon?.shop;
    Get.until((route) => route.settings.name == Routes.shell);
    Get.find<ShellViewModel>().select(NearbyViewModel.tab);
    if (shop != null) Get.find<NearbyViewModel>().showShop(shop);
  }

  void undoUsed() {
    // 방금 사용함에서 되돌린 거라, 닫을 때 "사용하셨나요?"를 묻지 않는다
    _askedUsed = true;
    _repository.setUsed(id, used: false);
    AppToast.show('다시 사용 가능으로 옮겼어요');
  }

  /// 원본 이미지. 직접 입력한 기프티콘이면 null
  File? get image {
    final g = gifticon;
    return g == null ? null : _repository.imageOf(g);
  }

  /// 위쪽 전환에서 "원본"을 골랐는지
  final showOriginal = false.obs;

  /// 다시 그린 바코드를 믿을 수 없을 때, 대신 보여 줄 원본의 바코드 자리
  final barcodeBox = Rxn<Rect>();

  /// 다시 그린 바코드가 원본과 똑같이 읽히는지 앱이 스스로 확인한다. 아니면 원본의 바코드를 잘라 보여 준다
  Future<void> _checkBarcode() async {
    final g = gifticon;
    final file = image;
    barcodeBox.value = null;
    if (g == null || file == null) return;
    try {
      final box = await BarcodeDrawing.originalBoxIfUnsafe(g, file.path, reader: _reader);
      if (!isClosed && gifticon?.barcode == g.barcode) barcodeBox.value = box;
    } catch (e) {
      logger.w('바코드 확인 실패', error: e);
    }
  }

  Future<void> copyNumber() async {
    final number = gifticon?.barcode;
    if (number == null) return;
    await Clipboard.setData(ClipboardData(text: number));
    AppToast.show('번호를 복사했어요');
  }
}
