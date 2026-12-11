import 'package:get/get.dart';
import 'package:getx_starter_kit/getx_starter_kit.dart';
import 'package:yeogicon/core/theme/app_colors.dart';
import 'package:yeogicon/core/theme/app_dimens.dart';
import 'package:yeogicon/core/theme/app_shadows.dart';
import 'package:yeogicon/core/theme/app_text_styles.dart';
import 'package:yeogicon/core/ui.dart';
import 'package:yeogicon/features/settings/presentation/settings_view_model.dart';
import 'package:yeogicon/shared/widgets/app_bottom_nav.dart';
import 'package:yeogicon/shared/widgets/app_field_group.dart';

/// 설정 탭: 위에 제때 쓴 개수 / 놓친 개수, 아래에 앱 정보
///
/// 시안의 알림 설정(만료 알림·알림 시각 등)과 개인정보 처리방침은 그 기능이 생길 때 같은 묶음 모양으로 더한다.
class SettingsView extends BaseView<SettingsViewModel> {
  const SettingsView({super.key});

  @override
  PreferredSizeWidget? appBar(BuildContext context) => null;

  @override
  Color? pageColor(BuildContext context) => AppColors.canvas;

  @override
  Widget body(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, AppBottomNav.contentInset),
      children: [
        SizedBox(
          height: 52,
          child: Align(alignment: Alignment.centerLeft, child: Text('설정', style: AppTextStyles.headline)),
        ),
        const Height(8),
        Obx(() => _Stats(used: controller.usedCount, expired: controller.expiredCount)),
        Padding(
          padding: const EdgeInsets.fromLTRB(2, 22, 2, 10),
          child: Text('앱 정보', style: AppTextStyles.groupTitle),
        ),
        AppFieldGroup(
          children: [
            _SettingRow(label: '오픈소스 라이선스', onTap: controller.openLicenses),
          ],
        ),
      ],
    );
  }
}

/// 제때 쓴 개수 | 놓쳐서 만료. 두 칸 가운데에 세로 구분선
class _Stats extends StatelessWidget {
  const _Stats({required this.used, required this.expired});

  final int used;
  final int expired;

  @override
  Widget build(BuildContext context) {
    Widget stat(String value, String label, Color color) => Expanded(
          child: Semantics(
            label: '$label $value',
            excludeSemantics: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: AppTextStyles.headline.copyWith(color: color)),
                Text(label, style: AppTextStyles.label.copyWith(color: AppColors.muted, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      decoration: BoxDecoration(
        color: AppColors.paper,
        borderRadius: BorderRadius.circular(AppDimens.radiusTicket),
        boxShadow: AppShadows.card,
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            stat('$used개', '제때 쓴 기프티콘', AppColors.brand),
            const VerticalDivider(width: 32, thickness: 1, color: AppColors.line),
            stat('$expired개', '놓쳐서 만료', expired > 0 ? AppColors.urgent : AppColors.primary),
          ],
        ),
      ),
    );
  }
}

/// 설정 한 줄: 왼쪽 이름, 오른쪽 값(선택)과 화살표
class _SettingRow extends StatelessWidget {
  const _SettingRow({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 15, 14, 15),
        child: Row(
          children: [
            Expanded(child: Text(label, style: AppTextStyles.itemTitle)),
            const Icon(Icons.chevron_right_rounded, size: 22, color: AppColors.placeholder),
          ],
        ),
      ),
    );
  }
}
