import 'package:get/get.dart';
import 'package:getx_starter_kit/getx_starter_kit.dart';
import 'package:yeogicon/app/routes/app_routes.dart';
import 'package:yeogicon/app/shell/shell_view_model.dart';
import 'package:yeogicon/core/utils/date_text.dart';
import 'package:yeogicon/features/alerts/data/alert_center.dart';
import 'package:yeogicon/features/gifticon/data/models/gifticon.dart';
import 'package:yeogicon/features/gifticon/data/repositories/gifticon_repository.dart';
import 'package:yeogicon/features/settings/presentation/settings_view_model.dart';

/// 받은 알림 화면의 상태와 동작
class AlertsViewModel extends BaseViewModel {
  AlertsViewModel(this.center, this._repository);

  final AlertCenter center;
  final GifticonRepository _repository;

  DateTime get today => _repository.today;

  /// 이번에 화면을 열었을 때 처음 보는 알림. 연 순간 읽음이 되지만, 닫을 때까지 빨간 점을 보여 준다
  final _fresh = <(DateTime, String)>{};

  bool isFresh(ReceivedAlert r) => !r.read || _fresh.contains((r.at, r.gifticon.id));

  @override
  void onReady() {
    super.onReady();
    _open();
  }

  Future<void> _open() async {
    await center.sync(); // 앱을 켜 둔 사이에 온 알림까지
    _fresh.addAll([
      for (final r in center.received)
        if (!r.read) (r.at, r.gifticon.id),
    ]);
    await center.markRead();
  }

  /// 날짜별 묶음 (오늘, 12월 23일 수요일)
  List<(String, List<ReceivedAlert>)> get groups {
    final byDay = <DateTime, List<ReceivedAlert>>{};
    for (final r in center.received) {
      byDay.putIfAbsent(DateText.dateOnly(r.at), () => []).add(r);
    }
    return [
      for (final MapEntry(key: day, value: items) in byDay.entries)
        (day == today ? '오늘' : '${DateText.monthDayOrYear(day, today)} ${DateText.weekday(day)}', items),
    ];
  }

  void openGifticon(Gifticon g) => Get.toNamed(Routes.gifticonDetail, arguments: g.id);

  void openSettings() {
    Get.until((route) => route.settings.name == Routes.shell);
    Get.find<ShellViewModel>().select(SettingsViewModel.tab);
  }
}
