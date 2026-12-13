import 'dart:ui' show ImageFilter;

import 'package:cupertino_native_better/cupertino_native_better.dart';
import 'package:flutter/foundation.dart';
import 'package:yeogicon/core/theme/app_colors.dart';
import 'package:yeogicon/core/theme/app_text_styles.dart';
import 'package:yeogicon/core/ui.dart';

class AppBottomNavItem {
  const AppBottomNavItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
    required this.symbol,
    required this.activeSymbol,
  });

  final String label;

  /// iOS 26 미만·Android에서 쓰는 머티리얼 아이콘 (고름 / 안 고름)
  final IconData icon;
  final IconData activeIcon;

  /// iOS 26 이상 진짜 리퀴드 글라스 바에서 쓰는 SF Symbols 이름
  final String symbol;
  final String activeSymbol;
}

/// 화면 아래에 떠 있는 하단 메뉴. 화면 위에 겹쳐 두고, 목록은 [contentInset]만큼 아래를 비운다.
///
/// - iOS 26 이상: 아이폰이 직접 그리는 리퀴드 글라스 탭 바 (cupertino_native_better의 CNTabBar)
/// - 그 밖 (iOS 26 미만, Android): 비슷하게 흐리게 비치는 반투명 바를 Flutter로 그린다
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({super.key, required this.items, required this.currentIndex, required this.onTap});

  final List<AppBottomNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  static const double barHeight = 58;
  static const double _iconSize = 22;
  static const double _labelGap = 5;
  static const double _sideGap = 16;
  static const double _bottomGap = 16;

  /// 목록 맨 아래에 더 둘 여백. 마지막 항목이 떠 있는 메뉴에 가리지 않게 한다.
  static const double contentInset = barHeight + _bottomGap + 12;

  @override
  Widget build(BuildContext context) {
    // iOS 앱일 때만 진짜 유리를 쓴다. shouldUseNativeGlass만 보면 Mac에서 돌리는 테스트(Codemagic)도
    // "macOS 26 이상"으로 잡혀 네이티브 바를 띄우다 실패한다.
    if (defaultTargetPlatform == TargetPlatform.iOS && PlatformVersion.shouldUseNativeGlass) {
      return SafeArea(
        top: false,
        child: CNTabBar(
          items: [
            for (final item in items)
              CNTabBarItem(label: item.label, icon: CNSymbol(item.symbol), activeIcon: CNSymbol(item.activeSymbol)),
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
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(_sideGap, 0, _sideGap, _bottomGap),
      child: _GlassBar(items: items, currentIndex: currentIndex, onTap: onTap),
    );
  }
}

/// iOS 26 미만·Android용 반투명 바: 뒤를 흐리게 비추는 흰 유리 알약
class _GlassBar extends StatelessWidget {
  const _GlassBar({required this.items, required this.currentIndex, required this.onTap});

  final List<AppBottomNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  static const _radius = BorderRadius.all(Radius.circular(AppBottomNav.barHeight / 2));

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        borderRadius: _radius,
        boxShadow: [BoxShadow(color: Color(0x2917202E), blurRadius: 26, offset: Offset(0, 8))],
      ),
      child: ClipRRect(
        borderRadius: _radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Container(
            height: AppBottomNav.barHeight,
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: AppColors.paper.withValues(alpha: 0.72),
              borderRadius: _radius,
              border: Border.all(color: AppColors.paper.withValues(alpha: 0.8)),
            ),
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
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            color: selected ? AppColors.primary.withValues(alpha: 0.07) : Colors.transparent,
            borderRadius: BorderRadius.circular(24),
          ),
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
