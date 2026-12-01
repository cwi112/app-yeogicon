import 'package:get/get.dart';
import 'package:getx_starter_kit/getx_starter_kit.dart';

/// 하단 탭 선택 상태
class ShellViewModel extends BaseViewModel {
  final index = 0.obs;

  void select(int i) => index.value = i;
}
