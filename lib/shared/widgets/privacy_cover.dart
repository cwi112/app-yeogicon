import 'package:flutter/services.dart';
import 'package:yeogicon/core/theme/app_colors.dart';
import 'package:yeogicon/core/theme/app_text_styles.dart';
import 'package:yeogicon/core/ui.dart';

/// 최근 앱 화면(앱 전환 화면)에 [child]가 찍히지 않게 가린다. 바코드처럼 남이 보면 안 되는 화면을 감싼다.
///
/// - 두 OS 공통: 앱이 전환을 시작하면(inactive) 남색 바탕 + 여기콘 글자로 덮고, 돌아오면 바로 걷는다.
/// - 안드로이드 13 이상: 덮개가 그려지기 전에 사진이 찍힐 수 있어서, 이 화면이 떠 있는 동안
///   최근 앱 사진 자체를 찍지 않게 한다 (MainActivity의 `yeogicon/privacy`). 화면 캡처는 막지 않는다.
class PrivacyCover extends StatefulWidget {
  const PrivacyCover({super.key, required this.child});

  final Widget child;

  static const _channel = MethodChannel('yeogicon/privacy');

  /// 안드로이드 13 이상에서 최근 앱 사진을 찍지 않게 한다. 다른 OS·버전에서는 아무 일도 하지 않는다.
  static Future<void> _hideFromRecents(bool hide) async {
    try {
      await _channel.invokeMethod<void>('setHiddenFromRecents', hide);
    } on MissingPluginException {
      // 아이폰·테스트 환경: 통로가 없다 (플러터 덮개만 쓴다)
    } on PlatformException {
      // 지원하지 않는 기기: 플러터 덮개만 쓴다
    }
  }

  @override
  State<PrivacyCover> createState() => _PrivacyCoverState();
}

class _PrivacyCoverState extends State<PrivacyCover> {
  /// 겹쳐 떠 있는 가림 화면 수 (바코드 화면 위의 원본 크게 보기). 마지막 하나가 닫힐 때만 가리기를 푼다
  static int _open = 0;

  late final AppLifecycleListener _lifecycle;
  bool _covered = false;

  @override
  void initState() {
    super.initState();
    _open++;
    PrivacyCover._hideFromRecents(true);
    _lifecycle = AppLifecycleListener(
      onInactive: () => _setCovered(true),
      onHide: () => _setCovered(true),
      onShow: () => _setCovered(false),
      onResume: () => _setCovered(false),
    );
  }

  void _setCovered(bool covered) {
    if (mounted && covered != _covered) setState(() => _covered = covered);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _open--;
    if (_open == 0) PrivacyCover._hideFromRecents(false);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.passthrough,
    children: [
      widget.child,
      if (_covered) const Positioned.fill(child: _Cover()),
    ],
  );
}

/// 덮개: 스플래시와 같은 남색 바탕 + 여기콘 글자
class _Cover extends StatelessWidget {
  const _Cover();

  @override
  Widget build(BuildContext context) => Semantics(
    label: '가려진 화면',
    excludeSemantics: true,
    // Material: 화면(Scaffold) 바깥이라 글자 기본 모양이 없어 노란 밑줄이 생긴다
    child: Material(
      color: AppColors.primary,
      child: Center(
        child: Text.rich(
          TextSpan(
            children: [
              const TextSpan(text: '여기'),
              TextSpan(
                text: '콘',
                style: TextStyle(color: AppColors.brand),
              ),
            ],
          ),
          style: AppTextStyles.logo.copyWith(color: AppColors.paper, fontSize: 34),
        ),
      ),
    ),
  );
}
