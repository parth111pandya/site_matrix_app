import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'app/bindings/initial_binding.dart';
import 'app/config/app_theme.dart';
import 'app/routes/app_pages.dart';
import 'app/routes/app_routes.dart';
import 'app/services/auth_service.dart';
import 'app/services/isar_service.dart';
import 'app/services/location_service.dart';
import 'app/services/notification_service.dart';
import 'app/services/sync_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Supabase — real project credentials
  // Override at build time via --dart-define=SUPABASE_URL=... for CI/CD
  await Supabase.initialize(
    url: const String.fromEnvironment(
      'SUPABASE_URL',
      defaultValue: 'https://oieuljsirdszkdahkwtu.supabase.co',
    ),
    anonKey: const String.fromEnvironment(
      'SUPABASE_ANON_KEY',
      defaultValue:
          'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im9pZXVsanNpcmRzemtkYWhrd3R1Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3Nzk5ODgzNDcsImV4cCI6MjA5NTU2NDM0N30.LCOkrlvtqaY5BHfVJ8NiHCkOUQt-QIC2Xw11xXMPNSc',
    ),
  );

  // Boot long-lived GetxServices in dependency order
  await Get.putAsync(() => IsarService().init(), permanent: true);
  await Get.putAsync(() => AuthService().init(), permanent: true);
  await Get.putAsync(() => NotificationService().init(), permanent: true);
  await Get.putAsync(() => SyncService().init(), permanent: true);
  await Get.putAsync(() => LocationService().init(), permanent: true);

  runApp(const SiteMatrixApp());
}

class SiteMatrixApp extends StatelessWidget {
  const SiteMatrixApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'SiteMatrix',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      initialRoute: _resolveInitialRoute(),
      getPages: AppPages.routes,
      initialBinding: InitialBinding(),
      defaultTransition: Transition.cupertino,
    );
  }

  String _resolveInitialRoute() {
    final auth = Get.find<AuthService>();
    return auth.isLoggedIn ? AppRoutes.home : AppRoutes.login;
  }
}
