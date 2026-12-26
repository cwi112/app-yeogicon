import 'package:get/get.dart';
import 'package:getx_starter_kit/getx_starter_kit.dart';
import 'package:yeogicon/app/routes/app_routes.dart';
import 'package:yeogicon/core/ui.dart';
import 'package:yeogicon/features/alerts/data/alert_center.dart';
import 'package:yeogicon/features/gifticon/data/models/gifticon.dart';
import 'package:yeogicon/features/gifticon/data/repositories/gifticon_repository.dart';
import 'package:yeogicon/shared/widgets/stub_tab_bar.dart';

enum GifticonTab {
  all('전체'),
  available('사용 가능'),
  used('사용함'),
  expired('만료');

  const GifticonTab(this.label);
  final String label;
}

/// 홈(내 기프티콘) 화면의 상태와 동작
class GifticonListViewModel extends BaseViewModel with GetSingleTickerProviderStateMixin {
  GifticonListViewModel(this._repository);

  final GifticonRepository _repository;

  /// 탭 머리와 밀어서 넘기는 목록이 함께 쓰는 탭 위치
  late final TabController tabController;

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
  /// - 사용 가능: 만료가 가까운 순
  /// - 사용함·만료: 최근 순
  /// - 전체: 사용 가능 → 만료 → 사용함 차례로 이어 붙임 (지금 챙길 것이 위로)
  List<Gifticon> itemsOf(GifticonTab t) {
    if (t == GifticonTab.all) {
      return [...itemsOf(GifticonTab.available), ...itemsOf(GifticonTab.expired), ...itemsOf(GifticonTab.used)];
    }
    final list = _repository.items.where((g) => _inTab(g, t)).toList()
      ..sort((a, b) => a.expiresAt.compareTo(b.expiresAt));
    return t == GifticonTab.available ? list : list.reversed.toList();
  }

  /// 절취선 탭 칸: 이름과 개수. 만료가 있으면 빨간 숫자로 알린다
  List<StubTab> get stubTabs => [
    for (final t in GifticonTab.values)
      StubTab(label: t.label, count: countOf(t), warn: t == GifticonTab.expired && countOf(t) > 0),
  ];

  /// 탭 [t]의 묶음 (머리, 기프티콘). 빈 묶음은 뺀다.
  /// 사용 가능한 것은 남은 날로 이번 주(7일 안) · 이번 달(30일 안) · 그 뒤로 나누고,
  /// 전체 탭에서는 만료 · 사용함 묶음을 뒤에 붙인다. 사용함·만료 탭은 머리 없이 한 묶음
  List<(String?, List<Gifticon>)> groupsOf(GifticonTab t) {
    if (t == GifticonTab.used || t == GifticonTab.expired) {
      final items = itemsOf(t);
      return items.isEmpty ? [] : [(null, items)];
    }
    final usable = itemsOf(GifticonTab.available);
    final groups = <(String?, List<Gifticon>)>[
      ('이번 주', usable.where((g) => g.daysLeft(today) <= 7).toList()),
      ('이번 달', usable.where((g) => g.daysLeft(today) > 7 && g.daysLeft(today) <= 30).toList()),
      ('그 뒤로', usable.where((g) => g.daysLeft(today) > 30).toList()),
      if (t == GifticonTab.all) ...[
        (GifticonTab.expired.label, itemsOf(GifticonTab.expired)),
        (GifticonTab.used.label, itemsOf(GifticonTab.used)),
      ],
    ];
    return groups.where((g) => g.$2.isNotEmpty).toList();
  }

  /// 일주일 안(0~7일)에 만료되는 사용 가능한 기프티콘 수
  int get dueThisWeek => _repository.items.where((g) => g.isUsable(today) && g.daysLeft(today) <= 7).length;

  void openDetail(Gifticon g) => Get.toNamed(Routes.gifticonDetail, arguments: g.id);

  void openAdd() => Get.toNamed(Routes.gifticonAdd);

  /// 안 본 알림이 있는지 (종에 빨간 점)
  bool get hasUnreadAlert => Get.find<AlertCenter>().hasUnread;

  void openNotifications() => Get.toNamed(Routes.alerts);
}
