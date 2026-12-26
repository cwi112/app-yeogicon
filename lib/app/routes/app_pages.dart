import 'package:get/get.dart';
import 'package:getx_starter_kit/getx_starter_kit.dart';
import 'package:yeogicon/app/routes/app_routes.dart';
import 'package:yeogicon/app/shell/shell_binding.dart';
import 'package:yeogicon/app/shell/shell_view.dart';
import 'package:yeogicon/features/alerts/presentation/alerts_binding.dart';
import 'package:yeogicon/features/alerts/presentation/alerts_view.dart';
import 'package:yeogicon/features/gifticon/presentation/add/gifticon_add_binding.dart';
import 'package:yeogicon/features/gifticon/presentation/add/gifticon_add_view.dart';
import 'package:yeogicon/features/gifticon/presentation/detail/gifticon_detail_binding.dart';
import 'package:yeogicon/features/gifticon/presentation/detail/gifticon_detail_view.dart';

/// 화면 주소 ↔ 화면(View) + 의존성 등록(Binding) 연결
abstract final class AppPages {
  static const initialRoute = Routes.shell;

  static final List<GetPage> routes = [
    basePage(name: Routes.shell, page: () => const ShellView(), binding: ShellBinding()),
    basePage(
      name: Routes.alerts,
      page: () => const AlertsView(),
      binding: AlertsBinding(),
      transition: Transition.rightToLeft,
    ),
    basePage(
      name: Routes.gifticonDetail,
      page: () => const GifticonDetailView(),
      binding: GifticonDetailBinding(),
      transition: Transition.rightToLeft,
    ),
    basePage(
      name: Routes.gifticonAdd,
      page: () => const GifticonAddView(),
      binding: GifticonAddBinding(),
      transition: Transition.downToUp,
      // 아래에서 올라오는 창: 뒤 화면을 왼쪽으로 밀지 않는다 (밀면 오른쪽에 검은 틈이 보인다)
    ).copy(fullscreenDialog: true),
    basePage(
      name: Routes.gifticonEdit,
      page: () => const GifticonAddView(),
      binding: GifticonAddBinding(),
      transition: Transition.downToUp,
    ).copy(fullscreenDialog: true),
  ];
}
