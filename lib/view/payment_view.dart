import 'package:flutter/material.dart';
import 'package:get/get.dart';

class PaymentView extends StatefulWidget {
  const PaymentView({super.key});

  @override
  State<PaymentView> createState() => _PaymentViewState();
}

class _PaymentViewState extends State<PaymentView> {
  String metode = "Transfer Bank";
  final namaBankC = TextEditingController();
  final nomorRekC = TextEditingController();
  final namaPemilikC = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final Map data = Get.arguments ?? {}; // total, kostum, durasi

    return Scaffold(
      appBar: AppBar(
        title: const Text("Pembayaran"),
        backgroundColor: Colors.brown,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Total Pembayaran: Rp ${data['total']}",
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.brown,
              ),
            ),
            const SizedBox(height: 20),

            // Dropdown metode
            DropdownButtonFormField<String>(
              value: metode,
              items: [
                "Transfer Bank",
                "Dana",
                "OVO",
                "Gopay",
                "COD",
              ].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (v) => setState(() => metode = v ?? metode),
              decoration: const InputDecoration(labelText: "Metode Pembayaran"),
            ),

            const SizedBox(height: 20),

            if (metode == "Transfer Bank") ...[
              TextField(
                controller: namaBankC,
                decoration: const InputDecoration(labelText: "Nama Bank"),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: nomorRekC,
                decoration: const InputDecoration(labelText: "Nomor Rekening"),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: namaPemilikC,
                decoration: const InputDecoration(
                  labelText: "Nama Pemilik Rekening",
                ),
              ),
            ],

            const Spacer(),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.brown),
                onPressed: () {
                  Get.back(
                    result: {
                      "metode": metode,
                      "nama_bank": namaBankC.text,
                      "no_rek": nomorRekC.text,
                      "pemilik": namaPemilikC.text,
                    },
                  );

                  Get.snackbar(
                    "Sukses",
                    "Metode pembayaran dipilih!",
                    snackPosition: SnackPosition.BOTTOM,
                  );
                },
                child: const Text("Konfirmasi Pembayaran"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
