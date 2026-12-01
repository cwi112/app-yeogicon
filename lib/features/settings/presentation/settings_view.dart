import 'package:getx_starter_kit/getx_starter_kit.dart';
import 'package:yeogicon/core/theme/app_colors.dart';
import 'package:yeogicon/core/theme/app_dimens.dart';
import 'package:yeogicon/core/theme/app_text_styles.dart';
import 'package:yeogicon/core/ui.dart';
import 'package:yeogicon/features/settings/presentation/settings_view_model.dart';
import 'package:yeogicon/shared/widgets/app_card.dart';

/// 설정 탭
class SettingsView extends BaseView<SettingsViewModel> {
  const SettingsView({super.key});

  @override
  PreferredSizeWidget? appBar(BuildContext context) => null;

  @override
  Color? pageColor(BuildContext context) => AppColors.canvas;

  @override
  Widget body(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(AppDimens.pageGutter, 20, AppDimens.pageGutter, 16),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 0, 4, 14),
          child: Text('설정', style: AppTextStyles.headline),
        ),
        AppCard(
          onTap: controller.openLicenses,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Icon(Icons.description_outlined, size: AppDimens.iconSize, color: AppColors.primary),
              const Width(12),
              Expanded(child: Text('오픈소스 라이선스', style: AppTextStyles.body)),
              const Icon(Icons.chevron_right_rounded, size: AppDimens.iconSize, color: AppColors.muted),
            ],
          ),
        ),
      ],
    );
  }
}
