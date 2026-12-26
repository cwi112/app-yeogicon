import 'package:get/get.dart';
import 'package:getx_starter_kit/getx_starter_kit.dart';
import 'package:yeogicon/core/theme/app_colors.dart';
import 'package:yeogicon/core/theme/app_dimens.dart';
import 'package:yeogicon/core/theme/app_shadows.dart';
import 'package:yeogicon/core/theme/app_text_styles.dart';
import 'package:yeogicon/core/ui.dart';
import 'package:yeogicon/features/alerts/presentation/widgets/alert_status.dart';
import 'package:yeogicon/features/settings/presentation/settings_view_model.dart';
import 'package:yeogicon/shared/widgets/app_bottom_nav.dart';
import 'package:yeogicon/shared/widgets/app_field_group.dart';

/// 설정 탭: 위에 사용 완료 / 기간 만료 개수, 아래에 알림 · 바코드 화면 · 위치 · 앱 정보 메뉴
class SettingsView extends BaseView<SettingsViewModel> {
  const SettingsView({super.key});

  @override
  PreferredSizeWidget? appBar(BuildContext context) => null;

  @override
  Color? pageColor(BuildContext context) => AppColors.canvas;

  @override
  Widget body(BuildContext context) {
    return ListView(
      padding: EdgeInsets.fromLTRB(20, 8, 20, AppBottomNav.contentInset),
      children: [
        SizedBox(
          height: 52,
          child: Align(alignment: Alignment.centerLeft, child: Text('설정', style: AppTextStyles.headline)),
        ),
        const Height(8),
        Obx(() => _Stats(used: controller.usedCount, expired: controller.expiredCount)),
        const _GroupTitle('알림'),
        Obx(() {
          final wanted = controller.settings.expiryAlert.value;
          // 앱에서 켜 뒀어도 휴대폰이 막고 있으면 오지 않으므로 꺼진 모습으로 보여 준다
          final allowed = controller.alerts.allowed.value;
          final on = wanted && allowed;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (wanted && !allowed) ...[const AlertBlockedCard(), const Height(10)],
              AppFieldGroup(
                children: [
                  _SwitchRow(
                    label: '만료 알림',
                    description: '유효기간이 끝나기 전에 알려 드려요',
                    value: on,
                    onChanged: controller.setExpiryAlert,
                  ),
                  _SettingRow(
                    label: '알림 시점',
                    value: controller.settings.alertDaysText,
                    enabled: on,
                    onTap: controller.pickAlertDays,
                  ),
                  _SettingRow(
                    label: '알림 시각',
                    value: controller.settings.alertTimeText,
                    enabled: on,
                    onTap: controller.pickAlertTime,
                  ),
                ],
              ),
              if (on) ...[const Height(10), const NextAlertBanner()],
            ],
          );
        }),
        const _GroupTitle('바코드 화면'),
        AppFieldGroup(
          children: [
            Obx(
              () => _SwitchRow(
                label: '화면 밝게',
                description: '바코드를 띄우면 화면을 가장 밝게 해서 매장에서 잘 찍혀요',
                value: controller.settings.brightenBarcode.value,
                onChanged: controller.setBrightenBarcode,
              ),
            ),
          ],
        ),
        const _GroupTitle('위치'),
        AppFieldGroup(
          children: [
            _SettingRow(label: '위치 권한', value: '휴대폰 설정에서 바꾸기', onTap: controller.openAppSettings),
          ],
        ),
        const _GroupTitle('앱 정보'),
        AppFieldGroup(
          children: [
            _SettingRow(label: '개인정보 처리방침', onTap: controller.comingSoon),
            _SettingRow(label: '오픈소스 라이선스', onTap: controller.openLicenses),
          ],
        ),
      ],
    );
  }
}

/// 사용 완료 개수 | 기간 만료 개수. 두 칸 가운데에 세로 구분선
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
            stat('$used개', '사용 완료', AppColors.brand),
            const VerticalDivider(width: 32, thickness: 1, color: AppColors.line),
            stat('$expired개', '기간 만료', expired > 0 ? AppColors.urgent : AppColors.primary),
          ],
        ),
      ),
    );
  }
}

/// 메뉴 묶음 위의 작은 제목
class _GroupTitle extends StatelessWidget {
  const _GroupTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(2, 22, 2, 10),
    child: Text(text, style: AppTextStyles.groupTitle),
  );
}

/// 설정 한 줄: 왼쪽 이름, 오른쪽 값(선택)과 화살표. [enabled]가 꺼지면 흐리게 보이고 눌리지 않는다
class _SettingRow extends StatelessWidget {
  const _SettingRow({required this.label, required this.onTap, this.value, this.enabled = true});

  final String label;
  final String? value;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = value;
    return InkWell(
      onTap: enabled ? onTap : null,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 200),
        opacity: enabled ? 1 : 0.4,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 15, 14, 15),
          child: Row(
            children: [
              Expanded(child: Text(label, style: AppTextStyles.itemTitle)),
              if (text != null) Text(text, style: AppTextStyles.label.copyWith(color: AppColors.muted)),
              const Icon(Icons.chevron_right_rounded, size: 22, color: AppColors.placeholder),
            ],
          ),
        ),
      ),
    );
  }
}

/// 켜고 끄는 설정 한 줄: 왼쪽 이름과 설명, 오른쪽 스위치. 줄 어디를 눌러도 바뀐다
class _SwitchRow extends StatelessWidget {
  const _SwitchRow({required this.label, required this.description, required this.value, required this.onChanged});

  final String label;
  final String description;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: InkWell(
        onTap: () => onChanged(!value),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 12, 12, 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: AppTextStyles.itemTitle),
                    const Height(2),
                    Text(description, style: AppTextStyles.caption),
                  ],
                ),
              ),
              const Width(8),
              // 아이폰에서는 아이폰 모양 스위치
              Switch.adaptive(
                value: value,
                onChanged: onChanged,
                activeTrackColor: AppColors.brand,
                activeThumbColor: AppColors.paper,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
