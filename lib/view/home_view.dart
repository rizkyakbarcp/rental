import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controller/costume_controller.dart';
import '../controller/theme_controller.dart';
import '../controller/auth_controller.dart';
import '../controller/supabase_controller.dart';
import '../services/hive_service.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  final controller = Get.find<CostumeController>();
  final themeC = Get.find<ThemeController>();
  final authC = Get.find<AuthController>();
  final SupabaseController? supa = Get.isRegistered<SupabaseController>()
      ? Get.find<SupabaseController>()
      : null;
  final searchC = TextEditingController();
  var searchQuery = ''.obs;

  @override
  void initState() {
    super.initState();
    controller.fetchCostumes();
    _syncFavoritesFromCloud();
  }

  Future<void> _syncFavoritesFromCloud() async {
    try {
      final s = supa;
      if (s == null) return;
      final cloud = await s.getFavorites();
      for (var nama in cloud) {
        HiveService.addFavorite(nama);
      }
      setState(() {});
    } catch (e) {
      // ignore
    }
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      return Scaffold(
        drawer: _buildDrawer(),
        appBar: AppBar(
          title: const Text('Rental Kostum Adat Nusantara'),
          actions: [
            IconButton(
              icon: Icon(
                themeC.isDark.value ? Icons.wb_sunny : Icons.dark_mode,
              ),
              onPressed: () => themeC.toggleTheme(),
            ),
            IconButton(
              icon: const Icon(Icons.favorite, color: Colors.red),
              onPressed: () => Get.toNamed('/favorites'),
            ),
            PopupMenuButton<String>(
              onSelected: (v) {
                if (v == 'http') controller.method.value = FetchMethod.http;
                if (v == 'dio') controller.method.value = FetchMethod.dio;
                if (v == 'local') controller.method.value = FetchMethod.local;
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'http', child: Text('HTTP')),
                PopupMenuItem(value: 'dio', child: Text('Dio')),
                PopupMenuItem(value: 'local', child: Text('Local')),
              ],
            ),
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: () => authC.logout(),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: controller.fetchCostumes,
          icon: const Icon(Icons.refresh),
          label: Obx(() {
            final m = controller.method.value;
            return Text(
              m == FetchMethod.http
                  ? 'HTTP'
                  : m == FetchMethod.dio
                  ? 'Dio'
                  : 'Local',
            );
          }),
        ),
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color.fromARGB(255, 107, 22, 187), Color(0xFFFFCC80)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                _searchBox(),
                _statusBar(),

                // ============================
                //   SECTION LOCATION MODUL 5
                // ============================
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Location Tracking",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Card(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          children: [
                            ListTile(
                              leading: const Icon(
                                Icons.gps_fixed,
                                color: Colors.red,
                              ),
                              title: const Text("GPS Location (High Accuracy)"),
                              trailing: const Icon(Icons.arrow_forward),
                              onTap: () => Get.toNamed('/gps'),
                            ),
                            ListTile(
                              leading: const Icon(
                                Icons.network_cell,
                                color: Colors.blue,
                              ),
                              title: const Text("Network Provider"),
                              trailing: const Icon(Icons.arrow_forward),
                              onTap: () => Get.toNamed('/network'),
                            ),
                            ListTile(
                              leading: const Icon(
                                Icons.my_location,
                                color: Colors.green,
                              ),
                              title: const Text("Live Location (Real-Time)"),
                              trailing: const Icon(Icons.arrow_forward),
                              onTap: () => Get.toNamed('/live'),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                Expanded(child: _kostumList()),
              ],
            ),
          ),
        ),
      );
    });
  }

  // Drawer with menus
  Widget _buildDrawer() {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(color: Colors.brown),
            child: const Text(
              'Menu Aplikasi',
              style: TextStyle(fontSize: 20, color: Colors.white),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.home, color: Colors.brown),
            title: const Text('Beranda'),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: const Icon(Icons.add_box, color: Colors.brown),
            title: const Text('Tambah Kostum'),
            onTap: () {
              Navigator.pop(context);
              Get.toNamed('/add');
            },
          ),
          ListTile(
            leading: const Icon(Icons.history, color: Colors.brown),
            title: const Text('History Sewa'),
            onTap: () {
              Navigator.pop(context);
              Get.toNamed('/history');
            },
          ),
          ListTile(
            leading: const Icon(Icons.payment, color: Colors.brown),
            title: const Text('Metode Pembayaran'),
            onTap: () {
              Navigator.pop(context);
              Get.toNamed('/payment');
            },
          ),

          // ============================
          //  LOCATION MENU (MODUL 5)
          // ============================
          const Divider(),
          ListTile(
            leading: const Icon(Icons.gps_fixed, color: Colors.red),
            title: const Text('GPS Location'),
            onTap: () {
              Navigator.pop(context);
              Get.toNamed('/gps');
            },
          ),
          ListTile(
            leading: const Icon(Icons.network_cell, color: Colors.blue),
            title: const Text('Network Provider'),
            onTap: () {
              Navigator.pop(context);
              Get.toNamed('/network');
            },
          ),
          ListTile(
            leading: const Icon(Icons.my_location, color: Colors.green),
            title: const Text('Live Location'),
            onTap: () {
              Navigator.pop(context);
              Get.toNamed('/live');
            },
          ),

          const Divider(),
          ListTile(
            leading: const Icon(Icons.favorite, color: Colors.red),
            title: const Text('Favorit'),
            onTap: () {
              Navigator.pop(context);
              Get.toNamed('/favorites');
            },
          ),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.black87),
            title: const Text('Logout'),
            onTap: () {
              Navigator.pop(context);
              authC.logout();
            },
          ),
        ],
      ),
    );
  }

  Widget _searchBox() {
    return Container(
      padding: const EdgeInsets.all(12),
      child: TextField(
        controller: searchC,
        onChanged: (v) => searchQuery.value = v.toLowerCase(),
        decoration: InputDecoration(
          hintText: 'Cari kostum...',
          prefixIcon: const Icon(Icons.search, color: Colors.brown),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
        ),
      ),
    );
  }

  Widget _statusBar() {
    return Container(
      color: const Color.fromARGB(255, 215, 236, 18),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Obx(() => Text('Items: ${controller.costumes.length}')),
          Obx(() => Text('Last: ${controller.lastTimeMs.value} ms')),
        ],
      ),
    );
  }

  Widget _kostumList() {
    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(child: CircularProgressIndicator());
      }
      if (controller.lastError.value.isNotEmpty) {
        return Center(child: Text('Error: ${controller.lastError.value}'));
      }
      if (controller.costumes.isEmpty) {
        return const Center(child: Text("Tekan 'Muat Data' untuk memuat data"));
      }

      final filtered = controller.costumes.where((item) {
        final q = searchQuery.value;
        return item.nama.toLowerCase().contains(q) ||
            item.asal.toLowerCase().contains(q);
      }).toList();

      return ListView.builder(
        padding: const EdgeInsets.all(10),
        itemCount: filtered.length,
        itemBuilder: (context, index) {
          final item = filtered[index];
          final fav = HiveService.isFavorite(item.nama);
          return Card(
            elevation: 3,
            margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            color: const Color.fromARGB(255, 32, 32, 32),
            child: ListTile(
              leading: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  item.gambar,
                  width: 70,
                  height: 70,
                  fit: BoxFit.cover,
                ),
              ),
              title: Text(
                item.nama,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.brown,
                ),
              ),
              subtitle: Text(
                '${item.asal} • Rp ${item.hargaSewa}/hari',
                style: const TextStyle(color: Colors.brown),
              ),
              trailing: IconButton(
                icon: Icon(
                  fav ? Icons.favorite : Icons.favorite_border,
                  color: Colors.red,
                ),
                onPressed: () async {
                  if (fav) {
                    HiveService.removeFavorite(item.nama);
                    await supa?.removeFavorite(item.nama);
                  } else {
                    HiveService.addFavorite(item.nama);
                    await supa?.addFavorite(item.nama);
                  }
                  setState(() {});
                },
              ),
              onTap: () {
                Get.toNamed('/sewa', arguments: item);
              },
            ),
          );
        },
      );
    });
  }
}
