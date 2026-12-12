import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'controllers/auth_controller.dart';
import 'theme/app_theme.dart';
import 'routes/app_routes.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final authController = Get.put(AuthController(), permanent: true);
  await authController.initSession();
  runApp(const LaundryTrackApp(initialRoute: AppRoutes.splash));
}

class LaundryTrackApp extends StatelessWidget {
  final String initialRoute;

  const LaundryTrackApp({super.key, this.initialRoute = AppRoutes.login});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Laundry Track',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      initialRoute: initialRoute,
      getPages: AppRoutes.routes,
    );
  }
}
