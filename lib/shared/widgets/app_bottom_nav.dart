import 'package:cupertino_native_better/cupertino_native_better.dart';
import 'package:flutter/foundation.dart';
import 'package:yeogicon/core/theme/app_colors.dart';
import 'package:yeogicon/core/theme/app_text_styles.dart';
import 'package:yeogicon/core/ui.dart';

class AppBottomNavItem {
  const AppBottomNavItem({required this.label, required this.icon, required this.activeIcon});

  final String label;

  /// 탭 아이콘 (안 고름 / 고름). 두 OS가 같은 아이콘을 쓴다.
  /// iOS 26 이상 리퀴드 글라스 바에는 이 아이콘을 그림으로 바꿔 넣는다 (애플 기본 아이콘 안 씀)
  final IconData icon;
  final IconData activeIcon;
}

/// 하단 메뉴. 기기에 따라 두 가지 모양이다 ([floating]).
///
/// - 리퀴드 글라스를 쓰는 아이폰(iOS 26 이상): 아이폰이 직접 그리는 유리 탭 바 (cupertino_native_better의 CNTabBar).
///   화면 위에 떠 있어 목록이 그 뒤로 지나가고, 목록은 [contentInset]만큼 아래를 비운다. 주변 매장 목록을 펼치면 아래로 숨는다
/// - 그 밖 (iOS 26 미만, Android): 화면 맨 아래에 붙은 일반 하단 메뉴. 목록은 그 위에서 끝나고, 숨지 않는다
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({super.key, required this.items, required this.currentIndex, required this.onTap});

  final List<AppBottomNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  static const double barHeight = 58;
  static const double _iconSize = 22;
  static const double _labelGap = 5;
  static const double _bottomGap = 16;

  /// 리퀴드 글라스 유리 바를 화면 위에 띄우는 기기인지.
  /// iOS 앱일 때만 진짜 유리를 쓴다. shouldUseNativeGlass만 보면 Mac에서 돌리는 테스트(Codemagic)도
  /// "macOS 26 이상"으로 잡혀 네이티브 바를 띄우다 실패한다.
  static bool get floating => defaultTargetPlatform == TargetPlatform.iOS && PlatformVersion.shouldUseNativeGlass;

  /// 목록 맨 아래에 더 둘 여백. 떠 있는 유리 바일 때는 마지막 항목이 메뉴에 가리지 않게 그만큼,
  /// 일반 하단 메뉴일 때는 목록이 메뉴 위에서 끝나므로 숨 쉴 여백만
  static double get contentInset => floating ? barHeight + _bottomGap + 12 : 16;

  @override
  Widget build(BuildContext context) {
    if (floating) {
      return SafeArea(
        top: false,
        child: CNTabBar(
          items: [
            for (final item in items)
              CNTabBarItem(label: item.label, customIcon: item.icon, activeCustomIcon: item.activeIcon),
          ],
          currentIndex: currentIndex,
          onTap: onTap,
          tint: AppColors.brand,
          // 배민 하단 메뉴와 같은 크기: 아이콘 20pt, 이름 10pt (아이콘 기본값 24는 이름과 붙어 보였다)
          iconSize: _iconSize - 2,
          labelFontSize: 10,
          labelFontFamily: AppTextStyles.fontFamily,
          labelFontWeight: FontWeight.w500,
          selectedLabelFontWeight: FontWeight.w700,
          // 화면이 넘어가는 동안에도 바를 그린다. 기본값(true)은 넘어가는 동안 숨겼다가 끝나고 나타나서,
          // 바코드 화면에서 돌아올 때 바가 한 박자 늦게 "툭" 떴다.
          // 패키지가 경고하는 부작용(넘어가는 동안 위쪽 글자가 잠깐 안 보임)이 생기면 되돌린다.
          autoHideOnPageTransition: false,
        ),
      );
    }
    return _PlainBar(items: items, currentIndex: currentIndex, onTap: onTap);
  }
}

/// iOS 26 미만·Android용 일반 하단 메뉴: 화면 맨 아래에 붙은 흰 바, 위에 얇은 선
class _PlainBar extends StatelessWidget {
  const _PlainBar({required this.items, required this.currentIndex, required this.onTap});

  final List<AppBottomNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.paper,
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: AppBottomNav.barHeight + 4,
          child: Row(
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  child: _NavButton(item: items[i], selected: i == currentIndex, onTap: () => onTap(i)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({required this.item, required this.selected, required this.onTap});

  final AppBottomNavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.primary : AppColors.muted;
    return Semantics(
      selected: selected,
      button: true,
      label: item.label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox.expand(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(selected ? item.activeIcon : item.icon, size: AppBottomNav._iconSize, color: color),
              const SizedBox(height: AppBottomNav._labelGap),
              Text(
                item.label,
                textAlign: TextAlign.center,
                style: AppTextStyles.tiny.copyWith(
                  fontSize: 10.5,
                  color: color,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
