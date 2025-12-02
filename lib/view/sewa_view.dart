import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../model/costume.dart';
import '../services/hive_service.dart';
import '../controller/supabase_controller.dart';

class SewaView extends StatefulWidget {
  const SewaView({super.key});
  @override
  State<SewaView> createState() => _SewaViewState();
}

class _SewaViewState extends State<SewaView> {
  final penyewaC = TextEditingController();
  final waC = TextEditingController();
  final durasiC = TextEditingController(text: '1');
  String metode = 'Transfer Bank';
  String status = 'Pending';
  bool isSaving = false;

  final SupabaseController supa = Get.find<SupabaseController>();

  @override
  Widget build(BuildContext context) {
    final Costume kostum = Get.arguments as Costume;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Form Sewa'),
        backgroundColor: Colors.brown,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text(
              'Kostum: ${kostum.nama}',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: penyewaC,
              decoration: const InputDecoration(labelText: 'Nama Penyewa'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: waC,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Nomor WA'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: durasiC,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Durasi (hari)'),
            ),
            const SizedBox(height: 12),

            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.brown),
              onPressed: () async {
                final penyewa = penyewaC.text.trim();
                final wa = waC.text.trim();
                final durasi = int.tryParse(durasiC.text.trim()) ?? 1;
                final total = durasi * kostum.hargaSewa;

                if (penyewa.isEmpty || wa.isEmpty) {
                  Get.snackbar('Error', 'Isi nama & WA penyewa');
                  return;
                }

                /// --- BUKA PAYMENT VIEW ---
                final pay = await Get.toNamed(
                  '/payment',
                  arguments: {
                    "total": total,
                    "kostum": kostum.nama,
                    "durasi": durasi,
                  },
                );

                if (pay == null) return;

                setState(() => isSaving = true);

                final Map<String, dynamic> trx = {
                  'kostum': kostum.nama,
                  'penyewa': penyewa,
                  'wa': wa,
                  'durasi': durasi,
                  'total': total,
                  'metode': pay["metode"],
                  'bank': pay["nama_bank"],
                  'rekening': pay["no_rek"],
                  'pemilik': pay["pemilik"],
                  'status': "Pending",
                  'tanggal': DateTime.now().toIso8601String(),
                  'gambar': kostum.gambar,
                };

                // simpan offline
                HiveService.addSewa(trx);

                // simpan online
                await supa.addTransaction(trx);

                setState(() => isSaving = false);
                Get.back();
                Get.snackbar('Sukses', 'Transaksi Berhasil Dicatat');
              },
              child: isSaving
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('Lanjut Pembayaran'),
            ),
          ],
        ),
      ),
    );
  }
}
