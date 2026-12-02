import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:yeogicon/app/app.dart';
import 'package:yeogicon/core/theme/app_theme.dart';
import 'package:yeogicon/core/ui.dart';
import 'package:yeogicon/features/gifticon/presentation/detail/gifticon_detail_view_model.dart';

void main() {
  setUp(Get.reset);

  testWidgets('홈에 일주일 안 만료 개수와 쿠폰 목록이 보인다', (tester) async {
    await tester.pumpWidget(const App());
    await tester.pumpAndSettle();

    expect(find.text('일주일 안에 쓸\n기프티콘이 3개 있어요'), findsOneWidget);
    expect(find.text('카페 아메리카노 T'), findsOneWidget);
    expect(find.text('전체 11'), findsOneWidget);
    expect(find.text('쓸 수 있음 8'), findsOneWidget);
  });

  testWidgets('쿠폰을 누르면 바코드 화면, 사용했어요를 누르면 사용함으로 옮겨진다', (tester) async {
    await tester.pumpWidget(const App());
    await tester.pumpAndSettle();

    await tester.tap(find.text('카페 아메리카노 T'));
    await tester.pumpAndSettle();
    expect(find.text('3일'), findsOneWidget);

    await tester.tap(find.text('사용했어요'));
    await tester.pumpAndSettle();
    expect(find.text('쓸 수 있음 7'), findsOneWidget);
    expect(find.text('사용함 3'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3)); // 안내 메시지가 사라질 때까지
    await tester.pumpAndSettle();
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
      expect(find.text('사용함 3'), findsOneWidget);
      await tester.pump(const Duration(seconds: 3)); // 안내 메시지가 사라질 때까지
      await tester.pumpAndSettle();
    });

    testWidgets('아직이요 → 그대로 두고 목록으로', (tester) async {
      GifticonDetailViewModel.askUsedAfter = Duration.zero;
      await openAndBack(tester);

      await tester.tap(find.text('아직이요'));
      await tester.pumpAndSettle();
      expect(find.text('사용함 2'), findsOneWidget);
      expect(find.text('카페 아메리카노 T'), findsOneWidget);
    });

    testWidgets('잠깐만 열었다 닫으면 묻지 않는다', (tester) async {
      await openAndBack(tester);
      expect(find.textContaining('사용하셨나요?'), findsNothing);
      expect(find.text('사용함 2'), findsOneWidget);
    });
  });

  testWidgets('목록을 옆으로 밀면 전체 → 쓸 수 있음 → 사용함 차례로 넘어간다', (tester) async {
    await tester.pumpWidget(const App());
    await tester.pumpAndSettle();

    // 쓸 수 있음: 사용한 기프티콘은 빠진다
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

  testWidgets('목록을 내리면 추가 버튼이 아래로 사라지고, 올리면 다시 나온다', (tester) async {
    await tester.pumpWidget(const App());
    await tester.pumpAndSettle();
    final button = find.text('기프티콘 추가').hitTestable();
    expect(button, findsOneWidget);

    await tester.drag(find.text('파인트 아이스크림'), const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(button, findsNothing); // 화면 밖으로 나가 눌리지 않음

    await tester.drag(find.text('BBQ'), const Offset(0, 100));
    await tester.pumpAndSettle();
    expect(button, findsOneWidget);
  });

  testWidgets('추가 화면에서 빈 칸으로 저장하면 비어 있는 칸을 알려 준다', (tester) async {
    await tester.pumpWidget(const App());
    await tester.pumpAndSettle();

    await tester.tap(find.text('기프티콘 추가'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('저장'));
    await tester.pumpAndSettle();

    expect(find.textContaining('비어 있는 칸을 채워 주세요'), findsOneWidget);
  });

  testWidgets('킷 화면 안의 글자에도 앱 기본 글꼴이 적용된다', (tester) async {
    await tester.pumpWidget(const App());
    await tester.pumpAndSettle();

    final context = tester.element(find.text('카페 아메리카노 T'));
    expect(Theme.of(context).textTheme.titleMedium?.fontFamily, AppTheme.fontFamily);
  });
}
