import 'package:get/get.dart';
import '../views/main_navigation_view.dart';
import '../views/form_order_view.dart';
import '../views/service_catalog_view.dart';
import '../views/order_list_view.dart';

class AppRoutes {
  static const String home = '/';
  static const String formOrder = '/form-order';
  static const String serviceCatalog = '/services';
  static const String orderList = '/orders';

  static final routes = [
    GetPage(
      name: home,
      page: () => MainNavigationView(),
    ),
    GetPage(
      name: formOrder,
      page: () => const FormOrderView(),
    ),
    GetPage(
      name: serviceCatalog,
      page: () => const ServiceCatalogView(),
    ),
    GetPage(
      name: orderList,
      page: () => OrderListView(),
    ),
  ];
}
