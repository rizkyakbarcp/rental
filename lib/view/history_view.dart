import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../services/hive_service.dart';
import '../controller/supabase_controller.dart';

class HistoryView extends StatelessWidget {
  const HistoryView({super.key});
  @override
  Widget build(BuildContext context) {
    final hist = HiveService.getSewaHistory();
    final SupabaseController? supa = Get.isRegistered<SupabaseController>()
        ? Get.find<SupabaseController>()
        : null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('History Penyewaan'),
        backgroundColor: Colors.brown,
        actions: [
          IconButton(
            onPressed: () async {
              if (supa == null) {
                Get.snackbar('Error', 'Supabase belum dikonfigurasi');
                return;
              }
              final list = HiveService.getSewaHistory();
              for (var e in list) {
                try {
                  await supa.addTransaction(Map<String, dynamic>.from(e));
                } catch (_) {}
              }
              Get.snackbar('Sukses', 'Sinkronisasi selesai (dicoba)');
            },
            icon: const Icon(Icons.sync),
          ),
        ],
      ),
      body: hist.isEmpty
          ? const Center(child: Text('Belum ada transaksi'))
          : ListView.builder(
              itemCount: hist.length,
              itemBuilder: (context, i) {
                final item = hist[i];
                final status = (item['status'] ?? 'Pending').toString();
                final color = status.toLowerCase() == 'lunas'
                    ? Colors.green
                    : Colors.orange;
                return Card(
                  margin: const EdgeInsets.all(10),
                  child: ListTile(
                    leading:
                        item['gambar'] != null &&
                            item['gambar'].toString().isNotEmpty
                        ? Image.network(
                            item['gambar'],
                            width: 60,
                            height: 60,
                            fit: BoxFit.cover,
                          )
                        : null,
                    title: Text(item['kostum'] ?? ''),
                    subtitle: Text(
                      'Penyewa: ${item['penyewa'] ?? '-'}\nDurasi: ${item['durasi'] ?? '-'} hari\nTotal: Rp ${item['total'] ?? 0}',
                    ),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: color,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            status,
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
