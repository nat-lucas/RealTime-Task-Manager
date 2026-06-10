import 'package:get/get.dart';
import '../../features/tasks/presentation/bindings/home_binding.dart';
import '../../features/tasks/presentation/pages/home_page.dart';

abstract final class Routes {
  static const String home = '/';
}

final List<GetPage<dynamic>> appPages = <GetPage<dynamic>>[
  GetPage<dynamic>(
    name: Routes.home,
    page: HomePage.new,
    binding: HomeBinding(),
  ),
];
