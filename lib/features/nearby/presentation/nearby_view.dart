import 'package:getx_starter_kit/getx_starter_kit.dart';
import 'package:yeogicon/core/theme/app_colors.dart';
import 'package:yeogicon/core/ui.dart';
import 'package:yeogicon/features/nearby/presentation/nearby_view_model.dart';
import 'package:yeogicon/shared/widgets/empty_view.dart';

/// 주변 매장 탭. 아직 준비 중 안내만 보여 준다.
class NearbyView extends BaseView<NearbyViewModel> {
  const NearbyView({super.key});

  @override
  PreferredSizeWidget? appBar(BuildContext context) => null;

  @override
  Color? pageColor(BuildContext context) => AppColors.canvas;

  @override
  Widget body(BuildContext context) => const EmptyView(
        icon: Icons.place_outlined,
        title: '주변 매장 알림을 준비하고 있어요',
        description: '기프티콘을 쓸 수 있는 매장 근처에 가면 알려 드릴게요',
      );
}
