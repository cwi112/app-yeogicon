import 'package:yeogicon/core/theme/app_colors.dart';
import 'package:yeogicon/core/theme/app_text_styles.dart';
import 'package:yeogicon/core/ui.dart';

/// 앱 전체 테마. GetMaterialApp의 theme에 넣는다.
abstract final class AppTheme {
  static const String fontFamily = AppTextStyles.fontFamily;

  static ThemeData get light => ThemeData(
        fontFamily: fontFamily,
        scaffoldBackgroundColor: AppColors.canvas,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.brand,
          primary: AppColors.primary,
          secondary: AppColors.brand,
          surface: AppColors.paper,
          error: AppColors.urgent,
        ),
        textSelectionTheme: const TextSelectionThemeData(cursorColor: AppColors.brand),
        // 누를 때 퍼지는 물결·회색 덮개를 모두 없앤다 (꾹 눌러도 버튼에 효과가 남지 않게)
        splashFactory: NoSplash.splashFactory,
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        hoverColor: Colors.transparent,
        textButtonTheme: const TextButtonThemeData(style: _noPressEffect),
        iconButtonTheme: const IconButtonThemeData(style: _noPressEffect),
        elevatedButtonTheme: const ElevatedButtonThemeData(style: _noPressEffect),
        filledButtonTheme: const FilledButtonThemeData(style: _noPressEffect),
        outlinedButtonTheme: const OutlinedButtonThemeData(style: _noPressEffect),
        // 꾹 누르면 뜨던 말풍선(툴팁)을 끈다. 화면 읽기(접근성)용 이름은 그대로 남는다
        tooltipTheme: const TooltipThemeData(triggerMode: TooltipTriggerMode.manual),
      );

  /// 버튼을 누르는 동안 겹쳐 그리는 색과 물결을 없앤 버튼 모양
  static const _noPressEffect = ButtonStyle(
    overlayColor: WidgetStatePropertyAll(Colors.transparent),
    splashFactory: NoSplash.splashFactory,
  );
}
