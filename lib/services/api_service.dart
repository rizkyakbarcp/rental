import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:http/http.dart' as http;
import '../model/costume.dart';

class ApiService {
  final String apiUrl;
  ApiService({required this.apiUrl});

  Future<Map<String, dynamic>> fetchWithHttp() async {
    final sw = Stopwatch()..start();
    try {
      final resp = await http.get(Uri.parse(apiUrl));
      sw.stop();
      if (resp.statusCode == 200) {
        final decoded = json.decode(resp.body);
        final list = (decoded as List)
            .map((e) => Costume.fromJson(Map<String, dynamic>.from(e)))
            .toList();
        return {'ok': true, 'timeMs': sw.elapsedMilliseconds, 'data': list};
      } else {
        return {
          'ok': false,
          'timeMs': sw.elapsedMilliseconds,
          'error': 'Status ${resp.statusCode}',
        };
      }
    } catch (e) {
      sw.stop();
      return {
        'ok': false,
        'timeMs': sw.elapsedMilliseconds,
        'error': e.toString(),
      };
    }
  }

  Future<Map<String, dynamic>> fetchWithDio() async {
    final dio = Dio();

    dio.interceptors.add(
      InterceptorsWrapper(
        onError: (DioException err, ErrorInterceptorHandler handler) {
          print('Dio onError: ${err.message}');
          handler.next(err);
        },
      ),
    );

    dio.interceptors.add(LogInterceptor(responseBody: true));

    final sw = Stopwatch()..start();
    try {
      final response = await dio.get(apiUrl);
      sw.stop();
      final data = response.data;
      final list = (data as List)
          .map((e) => Costume.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      return {'ok': true, 'timeMs': sw.elapsedMilliseconds, 'data': list};
    } catch (e) {
      sw.stop();
      return {
        'ok': false,
        'timeMs': sw.elapsedMilliseconds,
        'error': e.toString(),
      };
    }
  }
}
