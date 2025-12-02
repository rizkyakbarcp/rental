import 'dart:async';
import 'dart:typed_data';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/hive_service.dart';

class SupabaseController extends GetxController {
  final supabase = Supabase.instance.client;
  Timer? _queueTimer;

  @override
  void onInit() {
    super.onInit();

    // flush queue setiap 30 detik
    _queueTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      flushQueue();
    });

    // flush pertama kali saat init
    Future.delayed(const Duration(seconds: 1), () => flushQueue());
  }

  @override
  void onClose() {
    _queueTimer?.cancel();
    super.onClose();
  }

  // ------------------------------------------------------------
  // UPLOAD IMAGE
  // ------------------------------------------------------------
  Future<String?> uploadImage(Uint8List bytes, String filename) async {
    try {
      const bucket = 'kostum-images';
      final path = 'uploads/$filename';

      await supabase.storage.from(bucket).uploadBinary(path, bytes);

      // public URL benar & stabil
      final publicUrl = supabase.storage.from(bucket).getPublicUrl(path);
      return publicUrl;
    } catch (e) {
      print("❌ Upload error: $e");
      return null;
    }
  }

  // ------------------------------------------------------------
  // AUTH
  // ------------------------------------------------------------
  Future<bool> register(String email, String password) async {
    try {
      final res = await supabase.auth.signUp(email: email, password: password);
      return res.user != null;
    } catch (e) {
      print("❌ Register error: $e");
      return false;
    }
  }

  Future<bool> login(String email, String password) async {
    try {
      final res = await supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );
      return res.user != null;
    } catch (e) {
      print("❌ Login error: $e");
      return false;
    }
  }

  Future<void> signOut() async {
    try {
      await supabase.auth.signOut();
    } catch (e) {
      print("❌ Signout error: $e");
    }
  }

  // ------------------------------------------------------------
  // FAVORITE
  // ------------------------------------------------------------
  Future<void> addFavorite(String nama) async {
    final user = supabase.auth.currentUser;

    if (user == null) {
      return HiveService.enqueue({'type': 'addFavorite', 'nama': nama});
    }

    try {
      await supabase.from('favorites').insert({
        'user_id': user.id,
        'nama': nama,
      });
    } catch (e) {
      HiveService.enqueue({'type': 'addFavorite', 'nama': nama});
    }
  }

  Future<void> removeFavorite(String nama) async {
    final user = supabase.auth.currentUser;

    if (user == null) {
      return HiveService.enqueue({'type': 'removeFavorite', 'nama': nama});
    }

    try {
      await supabase.from('favorites').delete().match({
        'user_id': user.id,
        'nama': nama,
      });
    } catch (e) {
      HiveService.enqueue({'type': 'removeFavorite', 'nama': nama});
    }
  }

  Future<List<String>> getFavorites() async {
    final user = supabase.auth.currentUser;

    if (user == null) return [];

    try {
      final data = await supabase
          .from('favorites')
          .select('nama')
          .eq('user_id', user.id);

      return data.map<String>((e) => e['nama'].toString()).toList();
    } catch (e) {
      print("❌ Get favorites error: $e");
      return [];
    }
  }

  // ------------------------------------------------------------
  // TRANSACTIONS
  // ------------------------------------------------------------
  Future<void> addTransaction(Map<String, dynamic> trx) async {
    final user = supabase.auth.currentUser;
    final payload = {...trx};

    if (user != null) payload['user_id'] = user.id;

    try {
      await supabase.from('sewa').insert(payload);
    } catch (e) {
      HiveService.enqueue({'type': 'addTransaction', 'data': payload});
    }
  }

  // ------------------------------------------------------------
  // QUEUE SYSTEM
  // ------------------------------------------------------------
  Future<void> flushQueue() async {
    while (true) {
      final queue = HiveService.getQueue();
      if (queue.isEmpty) return;

      final item = Map<String, dynamic>.from(queue.first);
      final type = item['type'] ?? "";
      final user = supabase.auth.currentUser;

      try {
        if (type == 'addFavorite') {
          if (user == null) return;

          await supabase.from('favorites').insert({
            'user_id': user.id,
            'nama': item['nama'],
          });

          HiveService.removeQueueItemAt(0);
          continue;
        }

        if (type == 'removeFavorite') {
          if (user == null) return;

          await supabase.from('favorites').delete().match({
            'user_id': user.id,
            'nama': item['nama'],
          });

          HiveService.removeQueueItemAt(0);
          continue;
        }

        if (type == 'addTransaction') {
          final data = item['data'];
          if (user != null) data['user_id'] = user.id;

          await supabase.from('sewa').insert(data);
          HiveService.removeQueueItemAt(0);
          continue;
        }

        if (type == 'uploadImage') {
          // skip dan hapus
          HiveService.removeQueueItemAt(0);
          continue;
        }

        HiveService.removeQueueItemAt(0);
      } catch (e) {
        print("❌ Queue flush error: $e");
        return;
      }
    }
  }
}
