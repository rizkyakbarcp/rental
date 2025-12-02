import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../services/hive_service.dart';
import '../controller/costume_controller.dart';

class FavoritesView extends StatelessWidget {
  FavoritesView({super.key});
  final controller = Get.find<CostumeController>();

  @override
  Widget build(BuildContext context) {
    final favoriteNames = HiveService.getAllFavorites();
    final favorites = controller.costumes
        .where((item) => favoriteNames.contains(item.nama))
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Kostum Favorit"),
        backgroundColor: Colors.brown,
      ),
      body: favorites.isEmpty
          ? const Center(child: Text("Tidak ada favorit."))
          : ListView.builder(
              itemCount: favorites.length,
              itemBuilder: (context, index) {
                final item = favorites[index];
                return Card(
                  margin: const EdgeInsets.all(10),
                  color: Colors.orange[50],
                  child: ListTile(
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        item.gambar,
                        width: 60,
                        height: 60,
                        fit: BoxFit.cover,
                      ),
                    ),
                    title: Text(item.nama),
                    subtitle: Text(item.asal),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () {
                        HiveService.removeFavorite(item.nama);
                        Get.back();
                        Get.snackbar(
                          "Dihapus",
                          "${item.nama} dihapus dari favorit.",
                        );
                      },
                    ),
                  ),
                );
              },
            ),
    );
  }
}
