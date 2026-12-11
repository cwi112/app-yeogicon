import 'package:cupertino_native_better/cupertino_native_better.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get/get.dart';
import 'package:yeogicon/app/app_binding.dart';
import 'package:yeogicon/app/routes/app_pages.dart';
import 'package:yeogicon/core/theme/app_theme.dart';
import 'package:yeogicon/core/ui.dart';

class App extends StatelessWidget {
  const App({super.key});

  static const locale = Locale('ko', 'KR');

  @override
  Widget build(BuildContext context) {
    // 밝은 바탕이라 위쪽 상태 표시줄(시간·배터리) 아이콘을 어둡게
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(statusBarColor: Colors.transparent),
      // GetX 라우팅·다이얼로그·스낵바를 쓰려면 MaterialApp 대신 GetMaterialApp
      child: GetMaterialApp(
        title: '여기콘',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        // 날짜 고르기, 라이선스 화면 등 기본 화면을 한국어로
        // material_ui 쪽 번역은 GetX가 쓰는 머티리얼과 타입이 달라 이쪽을 쓴다 (core/ui.dart 설명 참고)
        locale: locale,
        supportedLocales: const [locale],
        // ignore: deprecated_member_use
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        initialBinding: AppBinding(),
        initialRoute: AppPages.initialRoute,
        getPages: AppPages.routes,
        // iOS 26 리퀴드 글라스 하단 메뉴가 그 위로 뜨는 창·화면보다 앞에 그려지지 않게 한다 (패키지 필수 설정)
        navigatorObservers: [CNTabBarRouteObserver()],
      ),
    );
  }
}
