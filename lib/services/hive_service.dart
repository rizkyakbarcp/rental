import 'package:hive/hive.dart';

class HiveService {
  static const String boxName = 'favorites';
  static const String sewaBoxName = 'sewa';
  static const String queueBoxName = 'sync_queue';

  static Future<void> init() async {
    if (!Hive.isBoxOpen(boxName)) await Hive.openBox(boxName);
    if (!Hive.isBoxOpen(sewaBoxName)) await Hive.openBox(sewaBoxName);
    if (!Hive.isBoxOpen(queueBoxName)) await Hive.openBox(queueBoxName);
  }

  // Favorites
  static void addFavorite(String nama) {
    final box = Hive.box(boxName);
    box.put(nama, true);
  }

  static void removeFavorite(String nama) {
    final box = Hive.box(boxName);
    box.delete(nama);
  }

  static bool isFavorite(String nama) {
    final box = Hive.box(boxName);
    return box.get(nama, defaultValue: false) == true;
  }

  static List<String> getAllFavorites() {
    final box = Hive.box(boxName);
    return box.keys.cast<String>().toList();
  }

  // Sewa (history)
  static void addSewa(Map<String, dynamic> data) {
    final box = Hive.box(sewaBoxName);
    box.add(data);
  }

  static List<Map> getSewaHistory() {
    final box = Hive.box(sewaBoxName);
    return box.values.cast<Map>().toList();
  }

  static void clearSewaHistory() {
    final box = Hive.box(sewaBoxName);
    box.clear();
  }

  // Queue for offline operations
  static Future<void> enqueue(Map<String, dynamic> op) async {
    final box = Hive.box(queueBoxName);
    // store as Map, key auto-index
    box.add(op);
  }

  static List<Map> getQueue() {
    final box = Hive.box(queueBoxName);
    return box.values.cast<Map>().toList();
  }

  static Future<void> removeQueueItemAt(int index) async {
    final box = Hive.box(queueBoxName);
    await box.deleteAt(index);
  }

  static Future<void> clearQueue() async {
    final box = Hive.box(queueBoxName);
    await box.clear();
  }
}
