import 'package:yeogicon/features/alerts/data/alert_phone.dart';
import 'package:yeogicon/features/alerts/data/alert_plan.dart';

/// 실제로 알림을 띄우지 않고 예약만 기억하는 가짜 휴대폰
class FakeAlertPhone implements AlertPhone {
  FakeAlertPhone({this.allowed = true, this.answer = true, this.launched});

  bool allowed;

  /// 허용 창에서 고를 답
  bool answer;
  String? launched;
  int requests = 0;
  final scheduled = <int, ({PlannedAlert alert, String payload})>{};
  late void Function(String payload) tap;

  @override
  Future<void> init({required void Function(String payload) onTap}) async => tap = onTap;

  @override
  Future<String?> launchPayload() async => launched;

  @override
  Future<bool> isAllowed() async => allowed;

  @override
  Future<bool> request() async {
    requests++;
    return allowed = answer;
  }

  @override
  Future<void> schedule(PlannedAlert alert, {required String payload}) async =>
      scheduled[alert.id] = (alert: alert, payload: payload);

  @override
  Future<Set<int>> pending() async => scheduled.keys.toSet();

  @override
  Future<void> cancel(int id) async => scheduled.remove(id);
}
