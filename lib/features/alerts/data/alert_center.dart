import 'dart:async';
import 'dart:developer';

import 'package:drift/drift.dart';
import 'package:get/get.dart' hide Value;
import 'package:yeogicon/core/database/app_database.dart';
import 'package:yeogicon/core/utils/date_text.dart';
import 'package:yeogicon/features/alerts/data/alert_phone.dart';
import 'package:yeogicon/features/alerts/data/alert_plan.dart';
import 'package:yeogicon/features/gifticon/data/models/gifticon.dart';
import 'package:yeogicon/features/gifticon/data/repositories/gifticon_repository.dart';
import 'package:yeogicon/features/settings/data/app_settings.dart';

/// 이미 온 알림에 들어 있던 기프티콘 하나
typedef ReceivedAlert = ({DateTime at, Gifticon gifticon, int daysLeft, bool read});

/// 만료 알림을 맡는 곳. 앱 전체에서 하나만 쓴다
///
/// 기프티콘이나 알림 설정이 바뀔 때마다 휴대폰 예약을 다시 맞추고, 지나간 예약을 받은 알림([received])으로 보여 준다.
class AlertCenter {
  AlertCenter(this._repository, this._settings, this._db, this._phone, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final GifticonRepository _repository;
  final AppSettings _settings;
  final AppDatabase _db;
  final AlertPhone _phone;
  final DateTime Function() _clock;

  /// 받은 알림. 최근 것부터, 같은 날은 급한 것부터
  final received = <ReceivedAlert>[].obs;

  /// 다음에 올 알림. 없으면 null
  final next = Rxn<PlannedAlert>();

  /// 휴대폰이 여기콘 알림을 허용하는지
  final allowed = true.obs;

  /// 안 본 알림이 있는지 (홈의 종에 빨간 점)
  bool get hasUnread => received.any((r) => !r.read);

  /// 만료 알림을 켰고 휴대폰도 허용한 상태
  bool get isOn => _settings.expiryAlert.value && allowed.value;

  /// 받은 알림을 보관하는 기간
  static const _keepDays = 60;

  static const _listPayload = 'list';

  final _workers = <Worker>[];
  late DateTime _day;

  /// 앱이 켜질 때 한 번. [onOpen]은 알림을 눌렀을 때 불린다. 기프티콘 하나짜리 알림이면 그 id, 여러 개면 null
  Future<void> start({required void Function(String? gifticonId) onOpen}) async {
    _day = _repository.today;
    void open(String payload) => onOpen(payload == _listPayload ? null : payload);
    try {
      await _phone.init(
        onTap: (payload) async {
          await sync(); // 방금 온 알림을 받은 알림에 넣고 연다
          open(payload);
        },
      );
    } catch (e) {
      log('알림 준비 실패: $e', name: 'Alerts');
    }
    _workers.addAll([
      ever(_repository.items, (_) => sync()),
      ever(_settings.expiryAlert, (_) => sync()),
      ever(_settings.alertDays, (_) => sync()),
      ever(_settings.alertMinutes, (_) => sync()),
    ]);
    await sync();
    try {
      final payload = await _phone.launchPayload();
      if (payload != null) open(payload);
    } catch (e) {
      log('눌러서 연 알림 확인 실패: $e', name: 'Alerts');
    }
  }

  void dispose() {
    for (final w in _workers) {
      w.dispose();
    }
  }

  /// 다른 앱에 갔다가 돌아왔을 때. 그동안 온 알림, 휴대폰 설정에서 바꾼 허용, 바뀐 날짜를 반영한다
  Future<void> onResumed() async {
    if (_day != _repository.today) {
      _day = _repository.today;
      _repository.items.refresh(); // 남은 날(D-3)을 오늘 기준으로 다시 그린다. sync도 함께 불린다
    }
    await sync();
  }

  Future<void>? _running;
  bool _again = false;

  /// 휴대폰 예약을 지금 목록과 설정에 맞춘다. 도는 중에 또 부르면 끝난 뒤 한 번만 더 돈다
  Future<void> sync() {
    final running = _running;
    if (running != null) {
      _again = true;
      return running;
    }
    return _running = _syncUntilDone();
  }

  Future<void> _syncUntilDone() async {
    do {
      _again = false;
      try {
        await _sync();
      } catch (e, s) {
        log('알림 예약 실패: $e', name: 'Alerts', stackTrace: s);
      }
    } while (_again);
    _running = null;
  }

  Future<void> _sync() async {
    allowed.value = await _phone.isAllowed();
    final now = _clock();
    final plan = isOn ? planOf(_repository.items, now: now) : const <PlannedAlert>[];

    // 1) 앞으로 올 알림 표를 새로 쓰고 오래된 것을 지운다. 이미 온 것은 그대로
    final t = _db.expiryAlerts;
    await _db.transaction(() async {
      await (_db.delete(t)..where((r) => r.at.isBiggerThanValue(now))).go();
      await (_db.delete(
        t,
      )..where((r) => r.at.isSmallerThanValue(DateTime(now.year, now.month, now.day - _keepDays)))).go();
      await _db.batch(
        (b) => b.insertAllOnConflictUpdate(t, [
          for (final a in plan)
            for (final i in a.items)
              ExpiryAlertsCompanion.insert(at: a.at, gifticonId: i.gifticon.id, daysLeft: i.daysLeft),
        ]),
      );
    });
    final rows = await _readReceived(now);
    received.assignAll(rows);
    next.value = plan.firstOrNull;

    // 2) 휴대폰 예약을 표에 맞춘다
    final pending = await _phone.pending();
    final planned = {for (final a in plan) a.id};
    for (final id in pending.difference(planned)) {
      if (!await _isStillComing(id, now)) await _phone.cancel(id);
    }
    for (final a in plan) {
      await _phone.schedule(a, payload: a.items.length == 1 ? a.items.single.gifticon.id : _listPayload);
    }
  }

  /// 시각은 지났지만 안드로이드가 배터리를 아끼느라 아직 띄우지 않은 오늘 알림인지.
  /// 지우면 영영 오지 않으므로 남긴다. 그 안의 것을 이미 썼거나 지웠으면 틀린 알림이라 지운다
  Future<bool> _isStillComing(int id, DateTime now) async {
    if (!isOn || id != PlannedAlert(at: now, items: const []).id) return false;
    final t = _db.expiryAlerts;
    final today = await (_db.select(
      t,
    )..where((r) => r.at.isBiggerOrEqualValue(DateText.dateOnly(now)) & r.at.isSmallerOrEqualValue(now))).get();
    return today.isNotEmpty &&
        today.every((r) {
          final g = _repository.find(r.gifticonId);
          return g != null && g.isUsable(now) && g.daysLeft(now) == r.daysLeft;
        });
  }

  Future<List<ReceivedAlert>> _readReceived(DateTime now) async {
    final t = _db.expiryAlerts;
    final rows =
        await (_db.select(t)
              ..where((r) => r.at.isSmallerOrEqualValue(now))
              ..orderBy([(r) => OrderingTerm.desc(r.at), (r) => OrderingTerm.asc(r.daysLeft)]))
            .get();
    final seen = <(DateTime, String)>{};
    return [
      for (final r in rows)
        // 삭제한 기프티콘은 빼고, 하루에 두 번 온 것(알림 시각을 바꾼 날)은 한 번만
        if (_repository.find(r.gifticonId) case final g? when seen.add((DateText.dateOnly(r.at), g.id)))
          (at: r.at, gifticon: g, daysLeft: r.daysLeft, read: r.read),
    ];
  }

  /// 지금 설정대로면 언제 무엇이 올지. 알림을 껐거나 허용 전이어도 계산한다
  List<PlannedAlert> planOf(Iterable<Gifticon> gifticons, {DateTime? now}) => AlertPlan.of(
    gifticons,
    daysBefore: _settings.alertDays.value,
    minutes: _settings.alertMinutes.value,
    now: now ?? _clock(),
  );

  /// 받은 알림을 읽음으로. [gifticonId]를 주면 그 기프티콘 것만 (휴대폰 알림을 눌러 바로 본 것)
  Future<void> markRead({String? gifticonId}) async {
    bool target(ReceivedAlert r) => !r.read && (gifticonId == null || r.gifticon.id == gifticonId);
    if (!received.any(target)) return;
    final now = _clock();
    await (_db.update(_db.expiryAlerts)..where((r) {
          final past = r.at.isSmallerOrEqualValue(now);
          return gifticonId == null ? past : past & r.gifticonId.equals(gifticonId);
        }))
        .write(const ExpiryAlertsCompanion(read: Value(true)));
    received.assignAll([
      for (final r in received) (at: r.at, gifticon: r.gifticon, daysLeft: r.daysLeft, read: r.read || target(r)),
    ]);
  }

  /// 휴대폰의 허용 창을 띄운다. 허용했으면 바로 예약까지 한다
  Future<bool> request() async {
    _settings.alertRequested.value = true;
    final ok = await _phone.request();
    await sync();
    return ok;
  }
}
