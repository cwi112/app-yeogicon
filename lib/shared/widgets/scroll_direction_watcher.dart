import 'package:flutter/rendering.dart' show ScrollDirection;
import 'package:yeogicon/core/ui.dart';

/// 목록을 손으로 내리면 [onScrollDown], 올리면 [onScrollUp]을 부른다. 맨 위에 닿으면 올린 것으로 본다.
///
/// 옆으로 미는 탭 넘김은 무시하고 세로 스크롤만 본다.
class ScrollDirectionWatcher extends StatelessWidget {
  const ScrollDirectionWatcher({
    super.key,
    required this.child,
    required this.onScrollDown,
    required this.onScrollUp,
  });

  final Widget child;
  final VoidCallback onScrollDown;
  final VoidCallback onScrollUp;

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollNotification>(
      onNotification: (n) {
        if (n.metrics.axis != Axis.vertical) return false;
        if (n is UserScrollNotification) {
          if (n.direction == ScrollDirection.reverse) onScrollDown();
          if (n.direction == ScrollDirection.forward) onScrollUp();
        }
        if (n is ScrollUpdateNotification && n.metrics.pixels <= n.metrics.minScrollExtent) onScrollUp();
        return false;
      },
      child: child,
    );
  }
}
