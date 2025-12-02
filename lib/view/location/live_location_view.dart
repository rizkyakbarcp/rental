import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

class LiveLocationView extends StatefulWidget {
  const LiveLocationView({super.key});

  @override
  State<LiveLocationView> createState() => _LiveLocationViewState();
}

class _LiveLocationViewState extends State<LiveLocationView> {
  LatLng? posisi;
  late final MapController mapController;

  @override
  void initState() {
    super.initState();
    mapController = MapController();
    mulaiLiveTracking();
  }

  Future<void> mulaiLiveTracking() async {
    await Geolocator.requestPermission();

    Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.best,
        distanceFilter: 2,
      ),
    ).listen((pos) {
      setState(() {
        posisi = LatLng(pos.latitude, pos.longitude);
      });

      mapController.move(
        LatLng(pos.latitude, pos.longitude),
        17,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Live Location Map")),
      body: posisi == null
          ? const Center(child: CircularProgressIndicator())
          : FlutterMap(
              mapController: mapController,
              options: MapOptions(
                initialCenter: posisi!,
                initialZoom: 17,
                interactionOptions:
                    const InteractionOptions(flags: InteractiveFlag.all),
              ),
              children: [
                TileLayer(
                  urlTemplate:
                      "https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png",
                  subdomains: const ['a', 'b', 'c'],
                ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: posisi!,
                      width: 40,
                      height: 40,
                      child: const Icon(
                        Icons.location_pin,
                        color: Colors.red,
                        size: 40,
                      ),
                    ),
                  ],
                ),
              ],
            ),
    );
  }
}
