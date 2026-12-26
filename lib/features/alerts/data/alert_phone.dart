import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:yeogicon/core/theme/app_colors.dart';
import 'package:yeogicon/features/alerts/data/alert_plan.dart';

/// 휴대폰의 알림 기능. 테스트에서는 가짜로 바꿔 쓴다
abstract interface class AlertPhone {
  /// [onTap]은 앱이 켜져 있을 때 알림을 누르면 불린다
  Future<void> init({required void Function(String payload) onTap});

  /// 꺼져 있던 앱을 알림을 눌러 켰으면 그 알림의 내용
  Future<String?> launchPayload();

  /// 휴대폰이 여기콘 알림을 허용하는지
  Future<bool> isAllowed();

  /// 휴대폰의 허용 창을 띄운다. 이미 거부했으면 창 없이 false
  Future<bool> request();

  Future<void> schedule(PlannedAlert alert, {required String payload});

  /// 아직 울리지 않은 예약 번호
  Future<Set<int>> pending();

  Future<void> cancel(int id);
}

/// flutter_local_notifications로 휴대폰에 직접 예약한다. 서버가 필요 없고 내용이 휴대폰 밖으로 나가지 않는다
class LocalAlertPhone implements AlertPhone {
  final _plugin = FlutterLocalNotificationsPlugin();

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
  IOSFlutterLocalNotificationsPlugin? get _ios =>
      _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();

  bool get _isAndroid => defaultTargetPlatform == TargetPlatform.android;

  @override
  Future<void> init({required void Function(String payload) onTap}) => _plugin.initialize(
    settings: const InitializationSettings(
      android: AndroidInitializationSettings('ic_notification'),
      // 권한은 request()에서 따로 묻는다
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    ),
    onDidReceiveNotificationResponse: (response) {
      final payload = response.payload;
      if (payload != null) onTap(payload);
    },
  );

  @override
  Future<String?> launchPayload() async {
    final details = await _plugin.getNotificationAppLaunchDetails();
    return details?.didNotificationLaunchApp == true ? details?.notificationResponse?.payload : null;
  }

  @override
  Future<bool> isAllowed() async => _isAndroid
      ? await _android?.areNotificationsEnabled() ?? false
      : (await _ios?.checkPermissions())?.isEnabled ?? false;

  @override
  Future<bool> request() async => _isAndroid
      ? await _android?.requestNotificationsPermission() ?? false
      : await _ios?.requestPermissions(alert: true, sound: true) ?? false;

  @override
  Future<void> schedule(PlannedAlert alert, {required String payload}) => _plugin.zonedSchedule(
    id: alert.id,
    title: alert.title,
    body: alert.body,
    payload: payload,
    scheduledDate: tz.TZDateTime.from(alert.at, tz.UTC), // 같은 순간을 가리키므로 시간대 목록이 필요 없다
    // 정각에 맞추려면 사용자가 권한을 하나 더 켜야 해서 쓰지 않는다. 배터리 절약 중이면 조금 늦을 수 있다
    androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    notificationDetails: NotificationDetails(
      android: AndroidNotificationDetails(
        'expiry',
        '만료 알림',
        channelDescription: '기프티콘 유효기간이 끝나기 전에 알려 드려요',
        icon: 'ic_notification',
        color: AppColors.brand,
        category: AndroidNotificationCategory.reminder,
        styleInformation: BigTextStyleInformation(alert.body), // 여러 줄을 다 보여 준다
      ),
      iOS: const DarwinNotificationDetails(),
    ),
  );

  @override
  Future<Set<int>> pending() async => {for (final p in await _plugin.pendingNotificationRequests()) p.id};

  @override
  Future<void> cancel(int id) => _plugin.cancel(id: id);
}
