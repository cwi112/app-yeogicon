import 'package:material_ui/material_ui.dart';

/// 앱 전체 테마. MaterialApp의 theme에 넣는다.
abstract final class AppTheme {
  /// 기본 글꼴. pubspec.yaml의 fonts family 이름과 같아야 한다.
  /// 가변 글꼴이라 fontWeight(w100~w900)만 바꾸면 굵기가 바뀐다.
  static const String fontFamily = 'NotoSansKR';

  static ThemeData get light => ThemeData(
        fontFamily: fontFamily,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      );
}
