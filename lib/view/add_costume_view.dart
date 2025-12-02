import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:file_picker/file_picker.dart';
import '../controller/costume_controller.dart';
import '../controller/supabase_controller.dart';
import '../services/hive_service.dart';

class AddCostumeView extends StatefulWidget {
  const AddCostumeView({super.key});
  @override
  State<AddCostumeView> createState() => _AddCostumeViewState();
}

class _AddCostumeViewState extends State<AddCostumeView> {
  final namaC = TextEditingController();
  final asalC = TextEditingController();
  final deskripsiC = TextEditingController();
  final hargaC = TextEditingController();

  Uint8List? pickedBytes;
  bool isUploading = false;

  final CostumeController costumeC = Get.find<CostumeController>();
  final SupabaseController? supa = Get.isRegistered<SupabaseController>()
      ? Get.find<SupabaseController>()
      : null;

  // --- PICK IMAGE ---
  Future<void> pickImage() async {
    final res = await FilePicker.platform.pickFiles(
      withData: true,
      type: FileType.image,
    );

    if (res != null && res.files.isNotEmpty) {
      setState(() {
        pickedBytes = res.files.first.bytes;
      });
    }
  }

  // --- UPLOAD & SAVE ---
  Future<void> uploadAndSave() async {
    final nama = namaC.text.trim();
    final asal = asalC.text.trim();
    final deskripsi = deskripsiC.text.trim();
    final harga = int.tryParse(hargaC.text.trim()) ?? 0;

    if (nama.isEmpty || asal.isEmpty) {
      Get.snackbar('Error', 'Nama & Asal harus diisi');
      return;
    }

    setState(() => isUploading = true);

    String gambarUrl = '';

    // --- Upload ke Supabase Storage ---
    if (pickedBytes != null && supa != null) {
      final fileName =
          'kostum_${DateTime.now().microsecondsSinceEpoch.toString()}.jpg';

      final url = await supa!.uploadImage(pickedBytes!, fileName);

      if (url != null) {
        gambarUrl = url;
      } else {
        // Simpan ke queue jika gagal upload
        await HiveService.enqueue({
          'type': 'uploadImage',
          'bytes': pickedBytes,
          'filename': fileName,
        });
      }
    }

    // Jika gagal semua → pakai default avatar
    if (gambarUrl.isEmpty) {
      gambarUrl = 'https://cdn-icons-png.flaticon.com/512/847/847969.png';
    }

    // Simpan ke controller lokal
    costumeC.addCostume(
      nama: nama,
      asal: asal,
      deskripsi: deskripsi,
      hargaSewa: harga,
      gambar: gambarUrl,
    );

    // --- Simpan ke Supabase Database (opsional) ---
    try {
      if (supa != null) {
        await supa!.supabase.from('kostum').insert({
          'nama': nama,
          'asal': asal,
          'deskripsi': deskripsi,
          'harga': harga,
          'gambar': gambarUrl,
        });
      }
    } catch (e) {
      print("Supabase insert error: $e");
    }

    setState(() => isUploading = false);
    Get.back();
    Get.snackbar("Sukses", "Kostum berhasil ditambahkan");
  }

  // --- UI ---
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Tambah Kostum"),
        backgroundColor: Colors.brown,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: namaC,
              decoration: const InputDecoration(labelText: "Nama Kostum"),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: asalC,
              decoration: const InputDecoration(labelText: "Asal Daerah"),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: deskripsiC,
              decoration: const InputDecoration(labelText: "Deskripsi"),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: hargaC,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Harga Sewa"),
            ),

            const SizedBox(height: 12),

            // PREVIEW IMAGE
            if (pickedBytes != null)
              Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Image.memory(pickedBytes!, fit: BoxFit.cover),
              ),

            TextButton.icon(
              onPressed: pickImage,
              icon: const Icon(Icons.image),
              label: const Text("Pilih Gambar"),
            ),

            const SizedBox(height: 12),

            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.brown),
              onPressed: isUploading ? null : uploadAndSave,
              child: isUploading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text("Tambah Kostum"),
            ),
          ],
        ),
      ),
    );
  }
}
