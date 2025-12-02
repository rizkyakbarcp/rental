import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Controllers
import 'controller/auth_controller.dart';
import 'controller/costume_controller.dart';
import 'controller/theme_controller.dart';
import 'controller/supabase_controller.dart';

// Services
import 'services/api_service.dart';
import 'services/local_service.dart';
import 'services/hive_service.dart';

// Views
import 'view/login_view.dart';
import 'view/register_view.dart';
import 'view/home_view.dart';
import 'view/favorites_view.dart';
import 'view/add_costume_view.dart';
import 'view/sewa_view.dart';
import 'view/history_view.dart';
import 'view/payment_view.dart'; // ← TAMBAHKAN INI

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Storages
  await GetStorage.init();
  await Hive.initFlutter();
  await HiveService.init();

  // Supabase Initialization
  const String supabaseUrl = 'https://cshtjphjdglsksjtcgtk.supabase.co';
  const String supabaseAnonKey =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImNzaHRqcGhqZGdsc2tzanRjZ3RrIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjI4NDA5MDgsImV4cCI6MjA3ODQxNjkwOH0.JBQtwMe5VdHb-qdYv_hCUG_fbDJcjC_RQVGv6mdSPfg';

  await Supabase.initialize(url: supabaseUrl, anonKey: supabaseAnonKey);

  // Services
  const apiUrl =
      'https://raw.githubusercontent.com/rizkyakbarcp/kostum-adat/main/kostum.json';

  final apiService = ApiService(apiUrl: apiUrl);
  final localService = LocalService(
    assetPath: 'assets/kostum_adat_indonesia.json',
  );

  // Register Controllers
  Get.put(SupabaseController());
  Get.put(AuthController());
  Get.put(ThemeController()).loadTheme();
  Get.put(
    CostumeController(apiService: apiService, localService: localService),
  );

  runApp(const JawaIjaWajaApp());
}

class JawaIjaWajaApp extends StatelessWidget {
  const JawaIjaWajaApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeC = Get.find<ThemeController>();

    return Obx(() {
      return GetMaterialApp(
        debugShowCheckedModeBanner: false,
        initialRoute: '/login',
        getPages: [
          GetPage(name: '/login', page: () => LoginView()),
          GetPage(name: '/register', page: () => RegisterView()),
          GetPage(name: '/home', page: () => HomeView()),
          GetPage(name: '/favorites', page: () => FavoritesView()),
          GetPage(name: '/add', page: () => const AddCostumeView()),
          GetPage(name: '/sewa', page: () => const SewaView()),
          GetPage(name: '/history', page: () => const HistoryView()),
          GetPage(name: '/payment', page: () => const PaymentView()),
        ],
        theme: ThemeData.light().copyWith(
          scaffoldBackgroundColor: const Color(0xFFFFEBCD),
          appBarTheme: const AppBarTheme(backgroundColor: Colors.brown),
          floatingActionButtonTheme: const FloatingActionButtonThemeData(
            backgroundColor: Colors.brown,
          ),
        ),
        darkTheme: ThemeData.dark(),
        themeMode: themeC.isDark.value ? ThemeMode.dark : ThemeMode.light,
      );
    });
  }
}
