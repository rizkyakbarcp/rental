import 'package:get/get.dart';
import '../model/costume.dart';
import '../services/api_service.dart';
import '../services/local_service.dart';

enum FetchMethod { http, dio, local }

class CostumeController extends GetxController {
  final ApiService apiService;
  final LocalService? localService;

  CostumeController({required this.apiService, this.localService});

  var costumes = <Costume>[].obs;
  var isLoading = false.obs;
  var lastTimeMs = 0.obs;
  var lastError = ''.obs;
  var method = FetchMethod.http.obs;

  Future<void> fetchCostumes() async {
    isLoading.value = true;
    lastError.value = '';
    costumes.clear();

    try {
      if (method.value == FetchMethod.local) {
        final list = await localService!.loadFromAsset();
        costumes.value = list;
        lastTimeMs.value = 0;
      } else if (method.value == FetchMethod.http) {
        final result = await apiService.fetchWithHttp();
        if (result['ok'] == true) {
          costumes.value = List<Costume>.from(result['data']);
          lastTimeMs.value = result['timeMs'] ?? 0;
        } else {
          lastError.value = result['error'] ?? 'Unknown';
        }
      } else {
        final result = await apiService.fetchWithDio();
        if (result['ok'] == true) {
          costumes.value = List<Costume>.from(result['data']);
          lastTimeMs.value = result['timeMs'] ?? 0;
        } else {
          lastError.value = result['error'] ?? 'Unknown';
        }
      }
    } catch (e) {
      lastError.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  void addCostume({
    required String nama,
    required String asal,
    required String deskripsi,
    required int hargaSewa,
    required String gambar,
  }) {
    final c = Costume(
      nama: nama,
      asal: asal,
      deskripsi: deskripsi,
      hargaSewa: hargaSewa,
      gambar: gambar,
    );
    costumes.add(c);
  }
}
