import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

class GPSLocationView extends StatefulWidget {
  const GPSLocationView({super.key});

  @override
  State<GPSLocationView> createState() => _GPSLocationViewState();
}

class _GPSLocationViewState extends State<GPSLocationView> {
  String lokasiText = "Belum mendapatkan lokasi";

  Future<void> getGPS() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      setState(() => lokasiText = "GPS tidak aktif");
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      setState(() => lokasiText = "Izin lokasi ditolak");
      return;
    }

    Position posisi = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    setState(() {
      lokasiText = "Lat: ${posisi.latitude}, Long: ${posisi.longitude}";
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("GPS Location")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(lokasiText, style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: getGPS,
              child: const Text("Dapatkan Lokasi GPS"),
            ),
          ],
        ),
      ),
    );
  }
}
