import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yeogicon/app/app.dart';
import 'package:yeogicon/app/shell/shell_view_model.dart';
import 'package:yeogicon/core/theme/app_theme.dart';
import 'package:yeogicon/core/database/app_database.dart';
import 'package:yeogicon/core/ui.dart';
import 'package:yeogicon/core/utils/date_text.dart';
import 'package:yeogicon/features/alerts/data/alert_center.dart';
import 'package:yeogicon/features/alerts/data/alert_phone.dart';
import 'package:yeogicon/features/alerts/presentation/alerts_view.dart';
import 'package:yeogicon/features/gifticon/data/models/gifticon.dart';
import 'package:yeogicon/features/gifticon/data/repositories/gifticon_repository.dart';
import 'package:yeogicon/features/gifticon/data/scan/gifticon_images.dart';
import 'package:yeogicon/features/gifticon/data/scan/image_reader.dart';
import 'package:yeogicon/features/gifticon/presentation/add/gifticon_add_view_model.dart';
import 'package:yeogicon/features/gifticon/presentation/detail/gifticon_detail_view_model.dart';
import 'package:yeogicon/features/nearby/presentation/nearby_view_model.dart';
import 'package:yeogicon/features/settings/data/app_settings.dart';

import 'fakes/fake_alert_phone.dart';

void main() {
  late AppDatabase db;
  late FakeAlertPhone phone;
  tearDown(() => db.close());

  setUp(() async {
    Get.reset();
    SharedPreferences.setMockInitialValues({});
    Get.put(await SharedPreferences.getInstance(), permanent: true);
    // 메모리에만 있는 임시 DB + 예시 기프티콘 11개
    db = AppDatabase(NativeDatabase.memory());
    final gifticons = GifticonRepository(db);
    await gifticons.seedSamples();
    Get.put(gifticons, permanent: true);
    Get.put(db, permanent: true);
    phone = FakeAlertPhone();
    Get.put<AlertPhone>(phone, permanent: true);
  });

  testWidgets('홈에 이번 주 만료 개수, 절취선 탭, 묶음 목록이 보인다', (tester) async {
    await tester.pumpWidget(const App());
    await tester.pumpAndSettle();

    expect(find.text('이번 주에 3개가\n사라져요', findRichText: true), findsOneWidget);
    expect(find.text('카페 아메리카노 T'), findsOneWidget);
    expect(find.bySemanticsLabel('전체 11'), findsOneWidget);
    expect(find.bySemanticsLabel('사용 가능 8'), findsOneWidget);
    expect(find.bySemanticsLabel('만료 1'), findsOneWidget);
    expect(find.text('이번 주'), findsOneWidget);
    expect(find.text('D-3'), findsOneWidget);
  });

  testWidgets('쿠폰을 누르면 바코드 화면, 사용했어요를 누르면 사용함으로 옮겨진다', (tester) async {
    await tester.pumpWidget(const App());
    await tester.pumpAndSettle();

    await tester.tap(find.text('카페 아메리카노 T'));
    await tester.pumpAndSettle();
    expect(find.text('3일'), findsOneWidget);

    await tester.tap(find.text('사용했어요'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('사용 가능 7'), findsOneWidget);
    expect(find.bySemanticsLabel('사용함 3'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3)); // 안내 메시지가 사라질 때까지
    await tester.pumpAndSettle();
  });

  testWidgets('앱을 전환하면 바코드 화면만 가리고, 돌아오면 다시 보인다', (tester) async {
    await tester.pumpWidget(const App());
    await tester.pumpAndSettle();
    final cover = find.bySemanticsLabel('가려진 화면');

    // 홈 목록은 가리지 않는다
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    expect(cover, findsNothing);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();

    await tester.tap(find.text('카페 아메리카노 T'));
    await tester.pumpAndSettle();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    expect(cover, findsOneWidget);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(cover, findsNothing);
    expect(find.text('3일'), findsOneWidget);
  });

  group('바코드를 띄웠다가 뒤로 가면 사용 여부를 묻는다', () {
    Future<void> openAndBack(WidgetTester tester) async {
      await tester.pumpWidget(const App());
      await tester.pumpAndSettle();
      await tester.tap(find.text('카페 아메리카노 T'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('뒤로'));
      await tester.pumpAndSettle();
    }

    final sheet = find.byType(BottomSheet);
    tearDown(() => GifticonDetailViewModel.askUsedAfter = const Duration(seconds: 5));

    testWidgets('사용했어요 → 사용함으로 옮기고 목록으로', (tester) async {
      GifticonDetailViewModel.askUsedAfter = Duration.zero;
      await openAndBack(tester);
      expect(find.textContaining('사용하셨나요?'), findsOneWidget);

      await tester.tap(find.descendant(of: sheet, matching: find.text('사용했어요')));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('사용함 3'), findsOneWidget);
      await tester.pump(const Duration(seconds: 3)); // 안내 메시지가 사라질 때까지
      await tester.pumpAndSettle();
    });

    testWidgets('아직이요 → 그대로 두고 목록으로', (tester) async {
      GifticonDetailViewModel.askUsedAfter = Duration.zero;
      await openAndBack(tester);

      await tester.tap(find.text('아직이요'));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('사용함 2'), findsOneWidget);
      expect(find.text('카페 아메리카노 T'), findsOneWidget);
    });

    testWidgets('사용함에서 다시 사용 가능으로 옮기고 닫으면 묻지 않는다', (tester) async {
      GifticonDetailViewModel.askUsedAfter = Duration.zero;
      await tester.pumpWidget(const App());
      await tester.pumpAndSettle();
      // 사용함 탭으로
      for (var i = 0; i < 2; i++) {
        await tester.fling(find.byType(PageView), const Offset(-300, 0), 1500);
        await tester.pumpAndSettle();
      }
      await tester.tap(find.text('아이스 아메리카노'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('다시 사용 가능으로 옮기기'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('뒤로'));
      await tester.pumpAndSettle();
      expect(find.textContaining('사용하셨나요?'), findsNothing);
      await tester.pump(const Duration(seconds: 3)); // 안내 메시지가 사라질 때까지
      await tester.pumpAndSettle();
    });

    testWidgets('잠깐만 열었다 닫으면 묻지 않는다', (tester) async {
      await openAndBack(tester);
      expect(find.textContaining('사용하셨나요?'), findsNothing);
      expect(find.bySemanticsLabel('사용함 2'), findsOneWidget);
    });
  });

  testWidgets('목록을 옆으로 밀면 전체 → 사용 가능 → 사용함 차례로 넘어간다', (tester) async {
    await tester.pumpWidget(const App());
    await tester.pumpAndSettle();

    // 사용 가능: 사용한 기프티콘은 빠진다
    await tester.fling(find.text('카페 아메리카노 T'), const Offset(-300, 0), 1500);
    await tester.pumpAndSettle();
    expect(find.text('카페 아메리카노 T'), findsOneWidget);
    expect(find.text('아이스 아메리카노'), findsNothing);

    // 사용함
    await tester.fling(find.text('카페 아메리카노 T'), const Offset(-300, 0), 1500);
    await tester.pumpAndSettle();
    expect(find.text('아이스 아메리카노'), findsOneWidget);
    expect(find.text('카페 아메리카노 T'), findsNothing);
  });

  testWidgets('하단 메뉴로 설정 탭에 갔다가 돌아올 수 있다', (tester) async {
    await tester.pumpWidget(const App());
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('설정'));
    await tester.pumpAndSettle();
    expect(find.text('만료 알림'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('내 기프티콘'));
    await tester.pumpAndSettle();
    expect(find.text('카페 아메리카노 T').hitTestable(), findsOneWidget);
  });

  testWidgets('설정에서 만료 알림을 끄면 알림 시점 · 시각이 흐려지고 눌리지 않는다', (tester) async {
    await tester.pumpWidget(const App());
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('설정'));
    await tester.pumpAndSettle();

    AnimatedOpacity timingOpacity() => tester.widget<AnimatedOpacity>(
      find.ancestor(of: find.text('알림 시점'), matching: find.byType(AnimatedOpacity)).first,
    );
    expect(timingOpacity().opacity, 1);

    await tester.tap(find.text('만료 알림'));
    await tester.pumpAndSettle();
    expect(timingOpacity().opacity, lessThan(1));
    expect(
      tester.widget<InkWell>(find.ancestor(of: find.text('알림 시점'), matching: find.byType(InkWell)).first).onTap,
      isNull,
    );
  });

  testWidgets('추가 화면에서 빈 칸으로 저장하면 비어 있는 칸을 알려 준다', (tester) async {
    await tester.pumpWidget(const App());
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('기프티콘 추가'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('저장'));
    await tester.pumpAndSettle();

    expect(find.text('교환처를 적어 주세요'), findsOneWidget);
    expect(find.text('유효기간 마지막 날을 골라 주세요'), findsOneWidget);
    expect(find.text('바코드 번호를 적어 주세요'), findsOneWidget);

    // 채운 칸의 안내만 바로 사라진다
    await tester.enterText(find.byType(TextField).first, '스타');
    await tester.pumpAndSettle();
    expect(find.text('교환처를 적어 주세요'), findsNothing);
    expect(find.text('바코드 번호를 적어 주세요'), findsOneWidget);

    // 추천 브랜드를 누르면 이름이 채워진다
    await tester.tap(find.text('스타벅스').last);
    await tester.pumpAndSettle();
    expect(Get.find<GifticonAddViewModel>().shop.text, '스타벅스');
  });

  /// 추가 화면을 열고 값을 채운 뒤 저장을 누른다
  Future<void> fillAndSave(WidgetTester tester, {required String barcode, required int days}) async {
    await tester.pumpWidget(const App());
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('기프티콘 추가'));
    await tester.pumpAndSettle();
    final vm = Get.find<GifticonAddViewModel>();
    vm.shop.text = '이디야커피';
    vm.barcode.text = barcode;
    vm.setExpiry(vm.today.add(Duration(days: days)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('저장'));
    await tester.pumpAndSettle();
  }

  Future<void> waitToast(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
  }

  group('만료 알림', () {
    testWidgets('허용 전이면 처음 저장한 뒤 한 번만 묻고, 받기를 누르면 예약된다', (tester) async {
      phone.allowed = false;
      await fillAndSave(tester, barcode: '555566667777', days: 30);
      expect(find.text('사라지기 전에 알려 드릴까요?'), findsOneWidget);
      expect(find.text('이디야커피, 3일 남았어요'), findsOneWidget);
      expect(phone.requests, 0); // 휴대폰의 허용 창은 "알림 받기"를 누른 다음에

      await tester.tap(find.text('알림 받기'));
      await tester.pumpAndSettle();
      expect(phone.requests, 1);
      expect(phone.scheduled, isNotEmpty);
      await waitToast(tester);
    });

    testWidgets('나중에를 누르면 다음 저장 때 다시 묻지 않는다', (tester) async {
      phone.allowed = false;
      await fillAndSave(tester, barcode: '555566667777', days: 30);
      await tester.tap(find.text('나중에'));
      await tester.pumpAndSettle();
      expect(phone.requests, 0);
      expect(Get.find<AppSettings>().alertPrompted.value, isTrue);

      await tester.tap(find.byTooltip('기프티콘 추가'));
      await tester.pumpAndSettle();
      final vm = Get.find<GifticonAddViewModel>();
      vm.shop.text = 'CU';
      vm.barcode.text = '888899990000';
      vm.setExpiry(vm.today.add(const Duration(days: 30)));
      await tester.pumpAndSettle();
      await tester.tap(find.text('저장'));
      await tester.pumpAndSettle();
      expect(find.text('사라지기 전에 알려 드릴까요?'), findsNothing);
      await waitToast(tester);
    });

    testWidgets('설정: 막혀 있으면 안내와 켜기, 켜면 다음 알림이 보이고 시점을 바꿀 수 있다', (tester) async {
      phone.allowed = false;
      await tester.pumpWidget(const App());
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('설정'));
      await tester.pumpAndSettle();
      expect(find.text('알림이 꺼져 있어요'), findsOneWidget);
      expect(find.textContaining('다음 알림은'), findsNothing);

      await tester.tap(find.text('켜기'));
      await tester.pumpAndSettle();
      expect(find.text('알림이 꺼져 있어요'), findsNothing);
      expect(find.textContaining('다음 알림은'), findsOneWidget);
      await waitToast(tester);

      await tester.tap(find.text('알림 시점'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('3일 전').last);
      await tester.tap(find.text('당일').last);
      await tester.pumpAndSettle();
      expect(find.text('하나 이상 골라 주세요'), findsOneWidget);
      await tester.tap(find.text('저장'));
      await tester.pumpAndSettle();
      expect(find.text('언제 알려 드릴까요?'), findsOneWidget); // 비어 있으면 저장되지 않는다
      await tester.tap(find.text('7일 전'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('저장'));
      await tester.pumpAndSettle();
      expect(find.text('언제 알려 드릴까요?'), findsNothing);
      expect(find.text('7일 전'), findsOneWidget);

      await tester.tap(find.text('알림 시각'));
      await tester.pumpAndSettle();
      expect(find.text('오전'), findsOneWidget); // 바퀴가 한국어로 나온다
      await tester.tap(find.text('취소'));
      await tester.pumpAndSettle();
      expect(find.text('오전 9:00'), findsOneWidget);
    });

    testWidgets('종에 새 알림 표시, 받은 알림에서 바코드 화면으로, 다시 열면 읽음', (tester) async {
      final at = DateTime.now().subtract(const Duration(seconds: 30));
      await db.into(db.expiryAlerts).insert(ExpiryAlertsCompanion.insert(at: at, gifticonId: 'sample-1', daysLeft: 3));
      await tester.pumpWidget(const App());
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('새 알림'));
      await tester.pumpAndSettle();
      expect(find.text('스타벅스, 3일 남았어요'), findsOneWidget);
      expect(find.byType(AlertDot), findsOneWidget);
      expect(Get.find<AlertCenter>().hasUnread, isFalse);

      await tester.tap(find.text('스타벅스, 3일 남았어요'));
      await tester.pumpAndSettle();
      expect(find.text('사용했어요'), findsOneWidget);
      await tester.tap(find.byTooltip('뒤로'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('뒤로'));
      await tester.pumpAndSettle();
      expect(find.byTooltip('새 알림'), findsNothing);

      await tester.tap(find.byTooltip('알림'));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDot), findsNothing);
      await tester.tap(find.text('알림 설정'));
      await tester.pumpAndSettle();
      expect(find.text('알림 시점'), findsOneWidget);
    });

    testWidgets('휴대폰 알림을 누르면 그 바코드 화면, 그 위에서 다른 알림을 누르면 바뀐다. 여러 개면 알림 화면', (tester) async {
      phone.launched = 'sample-1';
      await tester.pumpWidget(const App());
      await tester.pumpAndSettle();
      expect(find.text('9120 4471 0001'), findsOneWidget); // 꺼진 앱을 알림으로 켰을 때

      phone.tap('sample-2');
      await tester.pumpAndSettle();
      expect(find.text('9120 4471 0002'), findsOneWidget);

      phone.tap('list');
      await tester.pumpAndSettle();
      expect(find.text('받은 알림이 없어요'), findsOneWidget);
    });

    testWidgets('추가 화면에서 적는 중에 알림을 누르면 적던 내용을 지킨다', (tester) async {
      await tester.pumpWidget(const App());
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('기프티콘 추가'));
      await tester.pumpAndSettle();
      Get.find<GifticonAddViewModel>().shop.text = '이디야커피';
      phone.tap('sample-1');
      await tester.pumpAndSettle();
      expect(find.text('이디야커피'), findsOneWidget);
      await waitToast(tester);
    });
  });

  testWidgets('같은 바코드면 이미 등록된 것을 알려 주고, 보기를 누르면 그 바코드 화면으로 간다', (tester) async {
    await fillAndSave(tester, barcode: '9120 4471 0001', days: 30); // 예시 데이터 1번 (스타벅스)
    expect(find.text('이미 등록된 기프티콘이에요'), findsOneWidget);

    await tester.tap(find.text('등록된 것 보기'));
    await tester.pumpAndSettle();
    expect(find.text('기프티콘 추가'), findsNothing);
    expect(find.text('9120 4471 0001'), findsOneWidget);
    expect(Get.find<GifticonRepository>().items, hasLength(11));
  });

  testWidgets('짧은 번호와 지난 날짜는 한 번씩 묻고 저장한다. 상품명이 비면 자동 이름', (tester) async {
    await fillAndSave(tester, barcode: '1234', days: -3);
    final items = Get.find<GifticonRepository>().items;

    expect(find.text('바코드 번호가 짧아요'), findsOneWidget);
    await tester.tap(find.text('고칠게요'));
    await tester.pumpAndSettle();
    expect(items, hasLength(11));

    await tester.tap(find.text('저장'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('이대로 저장'));
    await tester.pumpAndSettle();
    expect(find.text('이미 기간이 지났어요'), findsOneWidget);
    await tester.tap(find.text('그래도 저장'));
    await tester.pumpAndSettle();
    expect(items.last.name, '이디야커피 기프티콘');
    await waitToast(tester);
  });

  /// 목록에서 첫 기프티콘(스타벅스)의 바코드 화면 → 수정
  Future<GifticonAddViewModel> openEdit(WidgetTester tester) async {
    await tester.pumpWidget(const App());
    await tester.pumpAndSettle();
    await tester.tap(find.text('카페 아메리카노 T'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('수정'));
    await tester.pumpAndSettle();
    expect(find.text('기프티콘 수정'), findsOneWidget);
    return Get.find<GifticonAddViewModel>();
  }

  testWidgets('수정: 저장된 값이 채워져 있고, 고치면 바코드 화면과 종류가 바뀐다', (tester) async {
    final vm = await openEdit(tester);
    expect(vm.shop.text, '스타벅스');
    expect(vm.barcode.text, '9120 4471 0001');

    vm.shop.text = 'GS25';
    vm.name.text = '';
    await tester.pumpAndSettle();
    await tester.tap(find.text('고친 내용 저장'));
    await tester.pumpAndSettle();
    expect(find.text('기프티콘 수정'), findsNothing);
    expect(find.text('GS25 기프티콘'), findsOneWidget);
    final g = Get.find<GifticonRepository>().find('sample-1')!;
    expect(g.category, GifticonCategory.store);
    expect(g.barcode, '912044710001');
    await waitToast(tester);
  });

  testWidgets('수정: 다른 기프티콘과 바코드가 같으면 막고, 보기를 누르면 그 기프티콘을 보여 준다', (tester) async {
    final vm = await openEdit(tester);
    vm.barcode.text = '9120 4471 0003'; // 예시 3번 BBQ
    await tester.tap(find.text('고친 내용 저장'));
    await tester.pumpAndSettle();
    expect(find.text('이미 등록된 기프티콘이에요'), findsOneWidget);
    await tester.tap(find.text('등록된 것 보기'));
    await tester.pumpAndSettle();
    expect(find.text('황금올리브 치킨 한 마리'), findsOneWidget);
    expect(Get.find<GifticonRepository>().find('sample-1')!.barcode, '912044710001');
  });

  testWidgets('삭제: 취소하면 그대로, 삭제하면 목록으로 돌아가고 사라진다', (tester) async {
    await openEdit(tester);
    final items = Get.find<GifticonRepository>().items;
    await tester.tap(find.text('삭제'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('취소'));
    await tester.pumpAndSettle();
    expect(items, hasLength(11));

    await tester.tap(find.text('삭제'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('삭제').last);
    await tester.pumpAndSettle();
    expect(items, hasLength(10));
    expect(find.text('카페 아메리카노 T'), findsNothing);
    expect(find.bySemanticsLabel('전체 10'), findsOneWidget);
    await waitToast(tester);
  });

  testWidgets('유효기간 칸을 누르면 달력이 뜨고, 90일을 고르면 그 날짜가 칸에 들어간다', (tester) async {
    await tester.pumpWidget(const App());
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('기프티콘 추가'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('마지막 날 고르기'));
    await tester.pumpAndSettle();
    expect(find.text('유효기간 마지막 날'), findsOneWidget);

    await tester.tap(find.text('90일'));
    await tester.pumpAndSettle();
    expect(find.text('90일 남음'), findsOneWidget);

    // 테스트 화면(800×600)은 키가 작아 버튼이 창 아래에 숨어 있다 → 보이게 스크롤
    await tester.ensureVisible(find.text('이 날짜로 정하기'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('이 날짜로 정하기'));
    await tester.pumpAndSettle();
    final today = DateTime.now();
    final expected = DateTime(today.year, today.month, today.day).add(const Duration(days: 90));
    expect(find.text(DateText.full(expected)), findsOneWidget);
  });

  testWidgets('기프티콘 추가 창이 올라오는 동안 뒤 화면은 움직이지 않는다 (오른쪽 검은 틈 없음)', (tester) async {
    await tester.pumpWidget(const App());
    await tester.pumpAndSettle();
    final home = find.text('카페 아메리카노 T').first; // 추가 화면 예시 글자와 겹치지 않게 홈 쪽만
    final before = tester.getTopLeft(home);

    await tester.tap(find.byTooltip('기프티콘 추가'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150)); // 올라오는 중간
    expect(tester.getTopLeft(home), before);
    await tester.pumpAndSettle();
  });

  testWidgets('달력에서 90일을 골랐다가 직접 고르기를 누르면 고른 날이 풀린다', (tester) async {
    await tester.pumpWidget(const App());
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('기프티콘 추가'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('마지막 날 고르기'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('90일'));
    await tester.pumpAndSettle();
    expect(find.text('90일 남음'), findsOneWidget);

    await tester.tap(find.text('직접 고르기'));
    await tester.pumpAndSettle();
    expect(find.text('날짜를 골라 주세요'), findsOneWidget);
    final today = DateTime.now();
    expect(find.text('${today.year}년 ${today.month}월'), findsOneWidget);
  });

  testWidgets('바코드 화면에서 근처 매장을 누르면 주변 매장 탭으로 간다', (tester) async {
    await tester.pumpWidget(const App());
    await tester.pumpAndSettle();
    await tester.tap(find.text('카페 아메리카노 T'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('근처 매장'));
    await tester.pumpAndSettle();
    expect(find.text('근처 매장'), findsNothing); // 바코드 화면이 닫혔다
    expect(Get.find<ShellViewModel>().index.value, NearbyViewModel.tab);
    expect(Get.find<NearbyViewModel>().filter.value, '스타벅스');
  });

  testWidgets('킷 화면 안의 글자에도 앱 기본 글꼴이 적용된다', (tester) async {
    await tester.pumpWidget(const App());
    await tester.pumpAndSettle();

    final context = tester.element(find.text('카페 아메리카노 T'));
    expect(Theme.of(context).textTheme.titleMedium?.fontFamily, AppTheme.fontFamily);
  });

  testWidgets('이미지로 등록: 읽은 값이 채워지고, 읽은 형식과 이미지까지 저장된다', (tester) async {
    late Directory temp;
    late GifticonRepository repository;
    late GifticonAddViewModel vm;
    await tester.runAsync(() async {
      temp = Directory.systemTemp.createTempSync('yeogicon_add');
      final source = File('${temp.path}/shot.png')..writeAsBytesSync([1, 2, 3]);
      repository = GifticonRepository(db, images: GifticonImages(Directory('${temp.path}/images')..createSync()));
      vm = GifticonAddViewModel(repository, reader: const _FakeReader(), pickFile: () async => source.path)..onInit();
      await vm.pickImage();
    });
    addTearDown(() => temp.deleteSync(recursive: true));

    expect(vm.shop.text, 'GS25');
    expect(vm.barcode.text, '8801 2345 6789 3');
    expect(vm.invalid, isEmpty);
    expect(vm.canSave.value, isTrue);

    await tester.pumpWidget(const App());
    await tester.pumpAndSettle();
    await tester.runAsync(vm.save);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    final saved = repository.items.single;
    expect(saved.barcode, '8801234567893');
    expect(saved.barcodeFormat, BarcodeFormat.ean13);
    expect(repository.imageOf(saved)?.existsSync(), isTrue);
    vm.onClose();
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    expect(repository.imageOf(saved)?.existsSync(), isTrue); // 저장한 이미지는 화면이 닫혀도 남는다
  });
}

class _FakeReader extends ImageReader {
  const _FakeReader();

  @override
  Future<ImageReading> read(String path, {bool text = true}) async => const ImageReading(
    barcodes: [
      ReadBarcode(value: '8801234567893', format: BarcodeFormat.ean13, box: Rect.fromLTRB(0.2, 0.3, 0.8, 0.4)),
    ],
    lines: [
      ReadLine(text: 'GS25 모바일 상품권', box: Rect.fromLTRB(0.2, 0.1, 0.8, 0.12)),
      ReadLine(text: '유효기간 2030.03.31', box: Rect.fromLTRB(0.2, 0.5, 0.8, 0.52)),
    ],
  );
}
