import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:yeogicon/features/gifticon/data/models/gifticon.dart';

part 'app_database.g.dart';

/// 기프티콘 표. 한 줄 = 기프티콘 하나 (마음북과 같은 drift 방식)
///
/// 종류·상태·바코드 형식은 이름 글자로 저장한다 (예: cafe, used, code128).
/// 유효기간·등록한 날·사용한 날은 날짜만 쓴다 (시각은 0시).
@DataClassName('GifticonRow')
class Gifticons extends Table {
  TextColumn get id => text()();
  TextColumn get shop => text()();
  TextColumn get name => text()();
  TextColumn get barcode => text()();
  TextColumn get barcodeFormat => textEnum<BarcodeFormat>().withDefault(Constant(BarcodeFormat.code128.name))();
  TextColumn get category => textEnum<GifticonCategory>().withDefault(Constant(GifticonCategory.other.name))();
  TextColumn get status => textEnum<GifticonStatus>().withDefault(Constant(GifticonStatus.available.name))();
  DateTimeColumn get expiresAt => dateTime()();
  DateTimeColumn get registeredAt => dateTime()();
  DateTimeColumn get usedAt => dateTime().nullable()();
  TextColumn get imagePath => text().nullable()();
  IntColumn get amount => integer().nullable()();
  TextColumn get memo => text().nullable()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// 만료 알림 표. 한 줄 = 한 번의 알림에 든 기프티콘 하나
///
/// 예약할 때 미리 적어 두고, [at]이 지나면 받은 알림이 된다 (알림이 올 때 앱이 꺼져 있어 그때는 적을 수 없다)
@DataClassName('AlertRow')
class ExpiryAlerts extends Table {
  DateTimeColumn get at => dateTime()();
  TextColumn get gifticonId => text()();

  /// 알림이 오는 날에 남은 날
  IntColumn get daysLeft => integer()();

  /// 알림 화면에서 봤는지
  BoolColumn get read => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {at, gifticonId};
}

/// 앱의 휴대폰 안 데이터베이스 (SQLite + drift). 앱을 지우기 전까지 남는다. 인터넷·서버 필요 없음
///
/// 표를 고쳤으면 코드를 다시 만든다: `fvm dart run build_runner build`
/// (그러면 `app_database.g.dart`가 새로 생긴다)
@DriftDatabase(tables: [Gifticons, ExpiryAlerts])
class AppDatabase extends _$AppDatabase {
  /// [executor]를 넘기지 않으면 휴대폰의 `yeogicon.sqlite` 파일을 연다.
  /// 테스트는 `NativeDatabase.memory()`를 넘겨 메모리에만 있는 임시 DB로 돌린다
  AppDatabase([QueryExecutor? executor]) : super(executor ?? driftDatabase(name: 'yeogicon'));

  /// 구조(스키마) 버전
  /// - v1: 처음 (기프티콘 표)
  /// - v2: 만료 알림 표 추가
  ///
  /// 출시 뒤 표·칸을 바꾸면 숫자를 1 올리고 [migration]의 onUpgrade에 옮기는 방법을 적는다.
  /// 그래야 쓰던 사람의 기프티콘이 지워지지 않는다
  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      // 같은 바코드 찾기(중복 막기)를 빠르게
      await customStatement('CREATE INDEX gifticons_barcode ON gifticons (barcode)');
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) await m.createTable(expiryAlerts);
    },
  );
}
