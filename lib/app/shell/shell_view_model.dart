import 'package:get/get.dart';
import 'package:getx_starter_kit/getx_starter_kit.dart';

/// 하단 탭 선택 상태
class ShellViewModel extends BaseViewModel {
  final index = 0.obs;

  /// 하단 메뉴를 아래로 숨기고 싶은 탭 번호 (주변 매장 목록을 펼쳤을 때). null이면 숨기지 않는다.
  /// 탭 번호로 두어, 다른 탭으로 가면 저절로 다시 보인다.
  final navHiddenOn = RxnInt();

  bool get navHidden => navHiddenOn.value == index.value;

  void select(int i) => index.value = i;
}
