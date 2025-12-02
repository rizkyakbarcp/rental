import 'dart:convert';
import 'package:flutter/services.dart';
import '../model/costume.dart';

class LocalService {
  final String assetPath;
  LocalService({required this.assetPath});

  Future<List<Costume>> loadFromAsset() async {
    final content = await rootBundle.loadString(assetPath);
    final data = json.decode(content) as List;
    return data
        .map((e) => Costume.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }
}
