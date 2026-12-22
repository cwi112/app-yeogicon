import 'package:drift/native.dart';
import 'package:yeogicon/core/ui.dart';
import 'package:flutter_naver_map/flutter_naver_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:yeogicon/app/shell/shell_view_model.dart';
import 'package:yeogicon/core/database/app_database.dart';
import 'package:yeogicon/features/gifticon/data/repositories/gifticon_repository.dart';
import 'package:yeogicon/features/nearby/data/kakao_place_api.dart';
import 'package:yeogicon/features/nearby/presentation/nearby_sheet.dart';
import 'package:yeogicon/features/nearby/presentation/nearby_view_model.dart';

/// 인터넷 없이 정해 둔 결과를 돌려주는 가짜 매장 검색
class _FakePlaces extends KakaoPlaceApi {
  _FakePlaces() : super(apiKey: 'test');

  @override
  Future<List<NearbyPlace>> searchShop(
    String shop, {
    required double lat,
    required double lng,
    int radius = 1000,
  }) async => const [];
}

void main() {
  late AppDatabase db;
  late GifticonRepository repository;
  late NearbyViewModel vm;

  setUp(() {
    Get.reset();
    db = AppDatabase(NativeDatabase.memory());
    repository = GifticonRepository(db);
    vm = Get.put(NearbyViewModel(Get.put(ShellViewModel()), repository, _FakePlaces()));
  });
  tearDown(() => db.close());

  Future<void> pumpSheet(WidgetTester tester) => tester.pumpWidget(
    GetMaterialApp(
      home: Scaffold(
        body: NearbySheet(
          vm: vm,
          controller: DraggableScrollableController(),
          sizes: const NearbySheetSizes(screen: 600, collapsed: 104, middle: 300, expanded: 540),
          bottomInset: 0,
        ),
      ),
    ),
  );

  Future<void> addStarbucks(DateTime expiresAt) =>
      repository.add(shop: '스타벅스', name: '아메리카노', barcode: '123412341234', expiresAt: expiresAt);

  testWidgets('등록한 기프티콘이 없으면 시트에 안내와 등록 버튼이 보인다', (tester) async {
    await pumpSheet(tester);
    expect(find.text('아직 등록한 기프티콘이 없어요'), findsOneWidget);
    expect(find.text('기프티콘 등록하기'), findsOneWidget);
  });

  testWidgets('기한이 지난 것만 있으면 쓸 수 있는 것이 없다고 알려 준다', (tester) async {
    await addStarbucks(DateTime.now().subtract(const Duration(days: 3)));
    await pumpSheet(tester);
    expect(find.text('지금 쓸 수 있는 기프티콘이 없어요'), findsOneWidget);
    expect(find.text('기프티콘 등록하기'), findsOneWidget);
  });

  testWidgets('쓸 수 있는 것을 등록하면 찾는 중으로, 찾아서 없으면 근처에 없다는 안내로 바뀐다', (tester) async {
    await pumpSheet(tester);
    await addStarbucks(DateTime.now().add(const Duration(days: 30)));
    await tester.pump();
    expect(find.text('주변 매장을 찾고 있어요'), findsOneWidget);
    expect(find.text('기프티콘 등록하기'), findsNothing);

    vm.onLocated(const NLatLng(37.5666, 126.9784));
    await tester.pumpAndSettle();
    expect(find.text('근처에 쓸 수 있는 매장이 없어요'), findsOneWidget);
  });

  test('찾지 못했으면 매장이 없는 것과 구분한다', () async {
    await addStarbucks(DateTime.now().add(const Duration(days: 30)));
    vm.searchedOnce.value = true;
    expect(vm.emptyReason, NearbyEmptyReason.noPlace);
    vm.searchFailed.value = true;
    expect(vm.emptyReason, NearbyEmptyReason.failed);
  });
}
