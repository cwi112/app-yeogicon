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
import 'package:yeogicon/features/gifticon/data/repositories/gifticon_repository.dart';
import 'package:yeogicon/features/gifticon/presentation/detail/gifticon_detail_view_model.dart';
import 'package:yeogicon/features/nearby/presentation/nearby_view_model.dart';

void main() {
  late AppDatabase db;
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

    // 근처 매장 알림은 처음엔 꺼져 있고, 누르면 켜진다
    Switch nearbySwitch() => tester.widget<Switch>(
      find.descendant(
        of: find.ancestor(of: find.text('근처 매장 알림'), matching: find.byType(InkWell)).first,
        matching: find.byType(Switch),
      ),
    );
    expect(nearbySwitch().value, isFalse);
    await tester.tap(find.text('근처 매장 알림'));
    await tester.pumpAndSettle();
    expect(nearbySwitch().value, isTrue);
  });

  testWidgets('추가 화면에서 빈 칸으로 저장하면 비어 있는 칸을 알려 준다', (tester) async {
    await tester.pumpWidget(const App());
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('기프티콘 추가'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('저장'));
    await tester.pumpAndSettle();

    expect(find.textContaining('비어 있는 칸을 채워 주세요'), findsOneWidget);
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
}
