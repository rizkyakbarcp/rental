import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'supabase_controller.dart';

class AuthController extends GetxController {
  final box = GetStorage();
  var isLoggedIn = false.obs;

  SupabaseController? get supa => Get.isRegistered<SupabaseController>()
      ? Get.find<SupabaseController>()
      : null;

  @override
  void onInit() {
    super.onInit();
    // if Supabase already has session, mark logged
    final sup = supa;
    if (sup != null && sup.supabase.auth.currentUser != null) {
      isLoggedIn.value = true;
      return;
    }

    final uname = box.read('username');
    final pass = box.read('password');
    if (uname != null && pass != null) isLoggedIn.value = true;
  }

  Future<void> register(String usernameOrEmail, String password) async {
    if (supa != null) {
      final ok = await supa!.register(usernameOrEmail, password);
      if (ok) {
        Get.snackbar('Sukses', 'Registrasi Supabase berhasil. Silakan login.');
        Get.offAllNamed('/login');
      } else {
        Get.snackbar('Gagal', 'Registrasi Supabase gagal.');
      }
    } else {
      // fallback local register
      box.write('username', usernameOrEmail);
      box.write('password', password);
      Get.snackbar('Sukses', 'Registrasi lokal berhasil');
      Get.offAllNamed('/login');
    }
  }

  Future<void> login(String usernameOrEmail, String password) async {
    if (supa != null) {
      final ok = await supa!.login(usernameOrEmail, password);
      if (ok) {
        isLoggedIn.value = true;
        Get.offAllNamed('/home');
        Get.snackbar('Sukses', 'Login Supabase berhasil');
      } else {
        Get.snackbar('Gagal', 'Login Supabase gagal');
      }
    } else {
      final savedUser = box.read('username');
      final savedPass = box.read('password');
      if (savedUser == usernameOrEmail && savedPass == password) {
        isLoggedIn.value = true;
        Get.offAllNamed('/home');
        Get.snackbar('Sukses', 'Login lokal berhasil');
      } else {
        Get.snackbar('Gagal', 'Username atau password salah (lokal)');
      }
    }
  }

  Future<void> logout() async {
    if (supa != null) {
      await supa!.signOut();
    } else {
      // clear GetStorage local login only if used
      // box.erase(); // optional: don't erase all data
    }
    isLoggedIn.value = false;
    Get.offAllNamed('/login');
  }
}
