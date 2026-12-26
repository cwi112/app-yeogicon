import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yeogicon/core/database/app_database.dart';
import 'package:yeogicon/features/alerts/data/alert_center.dart';
import 'package:yeogicon/features/gifticon/data/models/gifticon.dart';
import 'package:yeogicon/features/gifticon/data/repositories/gifticon_repository.dart';
import 'package:yeogicon/features/settings/data/app_settings.dart';

import '../../fakes/fake_alert_phone.dart';

void main() {
  late DateTime now;
  late AppDatabase db;
  late GifticonRepository repository;
  late AppSettings settings;
  late FakeAlertPhone phone;
  late AlertCenter center;
  final opened = <String?>[];

  setUp(() async {
    now = DateTime(2026, 12, 26, 8);
    opened.clear();
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
    repository = GifticonRepository(db, clock: () => now);
    settings = AppSettings(await SharedPreferences.getInstance());
    phone = FakeAlertPhone();
    center = AlertCenter(repository, settings, db, phone, clock: () => now);
  });
  tearDown(() async {
    center.dispose();
    await center.sync();
    await db.close();
  });

  var number = 10000000;
  Future<Gifticon> add(String shop, DateTime expiresAt) =>
      repository.add(shop: shop, name: '상품', barcode: '${number++}', expiresAt: expiresAt);

  /// 목록·설정이 바뀌어 저절로 도는 맞추기가 끝날 때까지
  Future<void> settle() async {
    await Future<void>.delayed(Duration.zero);
    await center.sync();
  }

  test('등록하면 예약되고, 날짜를 고치거나 사용하거나 삭제하면 다시 맞춘다', () async {
    await center.start(onOpen: opened.add);
    final g = await add('스타벅스', DateTime(2026, 12, 31));
    await settle();
    expect(phone.scheduled.keys, [20261228, 20261231]);
    expect(phone.scheduled[20261228]!.payload, g.id);
    expect(center.next.value!.at, DateTime(2026, 12, 28, 9));

    await repository.update(g.copyWith(expiresAt: DateTime(2027, 1, 10)));
    await settle();
    expect(phone.scheduled.keys, [20270107, 20270110]);

    await repository.setUsed(g.id, used: true);
    await settle();
    expect(phone.scheduled, isEmpty);
    expect(center.next.value, isNull);

    await repository.setUsed(g.id, used: false);
    await settle();
    expect(phone.scheduled, hasLength(2));
    await repository.delete(g.id);
    await settle();
    expect(phone.scheduled, isEmpty);
  });

  test('시점과 시각을 바꾸거나 끄면 예약도 바뀐다', () async {
    await center.start(onOpen: opened.add);
    await add('CU', DateTime(2026, 12, 31));
    settings.alertDays.value = [1];
    settings.alertMinutes.value = 18 * 60 + 30;
    await settle();
    expect(phone.scheduled.values.single.alert.at, DateTime(2026, 12, 30, 18, 30));

    settings.expiryAlert.value = false;
    await settle();
    expect(phone.scheduled, isEmpty);
  });

  test('휴대폰에서 막혀 있으면 예약하지 않고, 허용하면 바로 예약한다', () async {
    phone.allowed = false;
    await center.start(onOpen: opened.add);
    await add('CU', DateTime(2026, 12, 31));
    await settle();
    expect(center.allowed.value, isFalse);
    expect(phone.scheduled, isEmpty);

    expect(await center.request(), isTrue);
    expect(settings.alertRequested.value, isTrue);
    expect(phone.scheduled, hasLength(2));
  });

  test('시각이 지나면 받은 알림이 되고, 읽으면 앱을 다시 켜도 읽은 상태', () async {
    await center.start(onOpen: opened.add);
    final star = await add('스타벅스', DateTime(2026, 12, 29));
    await add('GS25', DateTime(2026, 12, 26));
    await settle();
    expect(center.received, isEmpty);

    now = DateTime(2026, 12, 26, 9, 5);
    phone.scheduled.remove(20261226); // 휴대폰이 울렸다
    await center.onResumed();
    expect(center.received.map((r) => (r.gifticon.shop, r.daysLeft)), [('GS25', 0), ('스타벅스', 3)]);
    expect(center.hasUnread, isTrue);

    await center.markRead(gifticonId: star.id);
    expect(center.received.map((r) => r.read), [false, true]);
    await center.markRead();
    expect(center.hasUnread, isFalse);
    final reopened = AlertCenter(repository, settings, db, phone, clock: () => now);
    await reopened.sync();
    expect(reopened.received, hasLength(2));
    expect(reopened.hasUnread, isFalse);

    // 사용한 것은 남고 삭제한 것은 빠진다
    await repository.setUsed(star.id, used: true);
    await settle();
    expect(center.received.last.gifticon.isUsed, isTrue);
    await repository.delete(star.id);
    await settle();
    expect(center.received.single.gifticon.shop, 'GS25');
  });

  test('늦게 오는 안드로이드 알림은 앱을 열어도 지우지 않지만, 이미 썼으면 지운다', () async {
    await center.start(onOpen: opened.add);
    final g = await add('CU', DateTime(2026, 12, 26));
    final other = await add('GS25', DateTime(2026, 12, 26));
    await settle();
    now = DateTime(2026, 12, 26, 9, 10); // 9시가 지났는데 아직 안 울림
    await center.onResumed();
    expect(phone.scheduled.keys, contains(20261226));

    await repository.delete(other.id);
    await settle();
    expect(phone.scheduled.keys, isNot(contains(20261226)));
    expect(center.received.single.gifticon.id, g.id);
  });

  test('60일이 지난 받은 알림은 지운다', () async {
    await center.start(onOpen: opened.add);
    await add('CU', DateTime(2026, 12, 26));
    await settle();
    now = DateTime(2027, 2, 24, 10);
    await center.onResumed();
    expect(center.received, hasLength(1));
    now = DateTime(2027, 2, 25, 10);
    await center.onResumed();
    expect(center.received, isEmpty);
  });

  test('알림을 누르면 하나는 그 기프티콘, 여러 개는 알림 화면. 꺼진 앱을 켠 알림도 같다', () async {
    phone.launched = 'some-id';
    await center.start(onOpen: opened.add);
    phone.tap('abc');
    await settle();
    phone.tap('list');
    await settle();
    expect(opened, ['some-id', 'abc', null]);
  });

  test('1.6.0에서 쓰던 저장소(v1)를 열면 기프티콘은 그대로 두고 알림 표만 더한다', () async {
    final old = AppDatabase(
      NativeDatabase.memory(
        setup: (raw) => raw
          ..execute('''
CREATE TABLE gifticons (id TEXT NOT NULL, shop TEXT NOT NULL, name TEXT NOT NULL, barcode TEXT NOT NULL,
  barcode_format TEXT NOT NULL DEFAULT 'code128', category TEXT NOT NULL DEFAULT 'other',
  status TEXT NOT NULL DEFAULT 'available', expires_at INTEGER NOT NULL, registered_at INTEGER NOT NULL,
  used_at INTEGER NULL, image_path TEXT NULL, amount INTEGER NULL, memo TEXT NULL, updated_at INTEGER NOT NULL,
  PRIMARY KEY (id))''')
          ..execute('CREATE INDEX gifticons_barcode ON gifticons (barcode)')
          ..execute(
            "INSERT INTO gifticons VALUES ('a', '스타벅스', '라떼', '91204471', 'ean13', 'cafe', 'available', "
            '1798642800, 1796050800, NULL, \'a.png\', NULL, NULL, 1796050800)',
          )
          ..execute('PRAGMA user_version = 1'),
      ),
    );
    final r = GifticonRepository(old, clock: () => now);
    await r.load();
    expect(
      (r.items.single.shop, r.items.single.barcodeFormat, r.items.single.imagePath),
      ('스타벅스', BarcodeFormat.ean13, 'a.png'),
    );
    expect(await old.select(old.expiryAlerts).get(), isEmpty);
    await old.close();
  });
}
