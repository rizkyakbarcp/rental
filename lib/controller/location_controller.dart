import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import '../services/location_service.dart';

class LocationController extends GetxController {
  final LocationService _locationService = LocationService();

  Rx<Position?> gpsPosition = Rx<Position?>(null);
  Rx<Position?> networkPosition = Rx<Position?>(null);
  Rx<Position?> livePosition = Rx<Position?>(null);

  Future<void> getGPS() async {
    bool allowed = await _locationService.checkPermission();
    if (!allowed) return;

    gpsPosition.value = await _locationService.getGPSLocation();
  }

  Future<void> getNetwork() async {
    bool allowed = await _locationService.checkPermission();
    if (!allowed) return;

    networkPosition.value = await _locationService.getNetworkLocation();
  }

  void startLiveTracking() async {
    bool allowed = await _locationService.checkPermission();
    if (!allowed) return;

    _locationService.getLiveLocation().listen((pos) {
      livePosition.value = pos;
    });
  }
}
