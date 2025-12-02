import 'package:get_storage/get_storage.dart';

class LocalStorage {
  static final box = GetStorage();

  static void saveUser(String username, String password) {
    box.write('username', username);
    box.write('password', password);
  }

  static String? getUsername() => box.read('username');
  static String? getPassword() => box.read('password');

  static void clearUser() {
    box.erase();
  }
}
