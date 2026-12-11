/// 화면 코드는 머티리얼 위젯을 이 파일로만 가져온다: `import 'package:yeogicon/core/ui.dart';`
///
/// Flutter 3.47부터 머티리얼 위젯이 material_ui 패키지로 분리됐지만,
/// GetX와 getx_starter_kit은 아직 flutter/material.dart를 쓴다.
/// 두 구현은 서로 다른 타입이라 섞으면 테마·글꼴이 적용되지 않으므로, GetX에 맞춰 이쪽으로 통일한다.
/// GetX가 material_ui로 옮겨 가면 아래 한 줄만 바꾼다.
library;

// ignore: deprecated_member_use
export 'package:flutter/material.dart';

// iOS 모양 아이콘(하단 메뉴). 같은 이유로 flutter 쪽을 쓴다.
// ignore: deprecated_member_use
export 'package:flutter/cupertino.dart' show CupertinoIcons;
