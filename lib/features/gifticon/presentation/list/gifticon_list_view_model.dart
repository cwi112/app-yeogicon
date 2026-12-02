import 'package:get/get.dart';
import 'package:getx_starter_kit/getx_starter_kit.dart';
import 'package:yeogicon/app/routes/app_routes.dart';
import 'package:yeogicon/core/ui.dart';
import 'package:yeogicon/features/gifticon/data/models/gifticon.dart';
import 'package:yeogicon/features/gifticon/data/repositories/gifticon_repository.dart';
import 'package:yeogicon/shared/feedback/app_toast.dart';

enum GifticonTab {
  all('전체'),
  available('쓸 수 있음'),
  used('사용함'),
  expired('기한 지남');

  const GifticonTab(this.label);
  final String label;
}

/// 홈(내 기프티콘) 화면의 상태와 동작
class GifticonListViewModel extends BaseViewModel with GetSingleTickerProviderStateMixin {
  GifticonListViewModel(this._repository);

  final GifticonRepository _repository;

  /// 2주 막대에 보여 줄 날 수
  static const stripDays = 14;

  /// 탭 머리와 밀어서 넘기는 목록이 함께 쓰는 탭 위치
  late final TabController tabController;

  /// 추가 버튼을 보여 줄지. 목록을 내리면 아래로 숨기고 올리면 다시 보여 준다.
  final addVisible = true.obs;

  void hideAdd() => addVisible.value = false;

  void showAdd() => addVisible.value = true;

  @override
  void onInit() {
    super.onInit();
    tabController = TabController(length: GifticonTab.values.length, vsync: this);
  }

  @override
  void onClose() {
    tabController.dispose();
    super.onClose();
  }

  DateTime get today => _repository.today;

  bool _inTab(Gifticon g, GifticonTab t) => switch (t) {
        GifticonTab.all => true,
        GifticonTab.available => g.isUsable(today),
        GifticonTab.used => g.isUsed,
        GifticonTab.expired => g.isExpired(today),
      };

  int countOf(GifticonTab t) => _repository.items.where((g) => _inTab(g, t)).length;

  /// 탭 [t]의 기프티콘.
  /// - 쓸 수 있음: 만료가 가까운 순
  /// - 사용함·기한 지남: 최근 순
  /// - 전체: 쓸 수 있음 → 기한 지남 → 사용함 차례로 이어 붙임 (지금 챙길 것이 위로)
  List<Gifticon> itemsOf(GifticonTab t) {
    if (t == GifticonTab.all) {
      return [
        ...itemsOf(GifticonTab.available),
        ...itemsOf(GifticonTab.expired),
        ...itemsOf(GifticonTab.used),
      ];
    }
    final list = _repository.items.where((g) => _inTab(g, t)).toList()
      ..sort((a, b) => a.expiresAt.compareTo(b.expiresAt));
    return t == GifticonTab.available ? list : list.reversed.toList();
  }

  /// 탭 머리 글자: "쓸 수 있음 6"
  List<String> get tabLabels => [for (final t in GifticonTab.values) '${t.label} ${countOf(t)}'];

  /// 일주일 안(0~7일)에 만료되는 쓸 수 있는 기프티콘 수
  int get dueThisWeek =>
      _repository.items.where((g) => g.isUsable(today) && g.daysLeft(today) <= 7).length;

  /// 오늘부터 [stripDays]일 동안 날짜별 만료 개수
  List<int> get stripCounts {
    final counts = List.filled(stripDays, 0);
    for (final g in _repository.items) {
      final d = g.daysLeft(today);
      if (g.isUsable(today) && d < stripDays) counts[d]++;
    }
    return counts;
  }

  void openDetail(Gifticon g) => Get.toNamed(Routes.gifticonDetail, arguments: g.id);

  void openAdd() => Get.toNamed(Routes.gifticonAdd);

  // 알림 목록은 만료 알림 기능과 함께 연결한다
  void openNotifications() => AppToast.show('만료 알림은 다음 단계에서 연결돼요');
}
