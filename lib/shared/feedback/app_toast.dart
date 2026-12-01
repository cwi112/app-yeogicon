import 'package:get/get.dart';
import 'package:yeogicon/core/theme/app_colors.dart';
import 'package:yeogicon/core/theme/app_text_styles.dart';
import 'package:yeogicon/core/ui.dart';

/// 화면 아래에 잠깐 뜨는 짧은 안내. ViewModel에서도 context 없이 부를 수 있다.
abstract final class AppToast {
  static void show(String message) {
    Get.closeAllSnackbars();
    Get.showSnackbar(
      GetSnackBar(
        messageText: Text(message, style: AppTextStyles.bodyStrong.copyWith(color: AppColors.paper)),
        backgroundColor: AppColors.primary,
        borderRadius: 14,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        duration: const Duration(seconds: 2),
        snackPosition: SnackPosition.BOTTOM,
      ),
    );
  }
}
