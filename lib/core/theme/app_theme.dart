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
        splashFactory: InkRipple.splashFactory,
      );
}
