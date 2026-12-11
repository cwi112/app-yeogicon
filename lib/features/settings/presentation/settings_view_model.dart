import 'package:get/get.dart';
import 'package:getx_starter_kit/getx_starter_kit.dart';
import 'package:yeogicon/core/ui.dart';
import 'package:yeogicon/features/gifticon/data/repositories/gifticon_repository.dart';

/// 설정 탭의 상태와 동작
class SettingsViewModel extends BaseViewModel {
  SettingsViewModel(this._repository);

  final GifticonRepository _repository;

  /// 사용함으로 옮긴 기프티콘 수 (제때 쓴 것)
  int get usedCount => _repository.items.where((g) => g.isUsed).length;

  /// 쓰지 못하고 만료된 기프티콘 수
  int get expiredCount => _repository.items.where((g) => g.isExpired(_repository.today)).length;

  void openLicenses() => showLicensePage(context: Get.context!, applicationName: '여기콘');
}
