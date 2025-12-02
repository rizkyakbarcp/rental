import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

class NetworkLocationView extends StatefulWidget {
  const NetworkLocationView({super.key});

  @override
  State<NetworkLocationView> createState() => _NetworkLocationViewState();
}

class _NetworkLocationViewState extends State<NetworkLocationView> {
  String lokasi = "Belum mendapatkan lokasi";

  Future<void> getNetworkLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      setState(() => lokasi = "Network provider mati");
      return;
    }

    LocationPermission perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) {
      perm = await Geolocator.requestPermission();
    }

    if (perm == LocationPermission.denied ||
        perm == LocationPermission.deniedForever) {
      setState(() => lokasi = "Izin lokasi ditolak");
      return;
    }

    Position p = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.low,
    );

    setState(() {
      lokasi = "Lat: ${p.latitude}, Long: ${p.longitude}";
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Network Provider")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(lokasi, style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: getNetworkLocation,
              child: const Text("Ambil Lokasi Network"),
            ),
          ],
        ),
      ),
    );
  }
}
