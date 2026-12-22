import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

final insideTempOffsetProvider = Provider<double>((ref) {
  return 1.7 + math.Random().nextDouble() * 0.6;
});

final outsideTempProvider = FutureProvider<double?>((ref) async {
  try {
    final uri = Uri.parse(
      'https://api.open-meteo.com/v1/forecast'
      '?latitude=30.5965&longitude=32.2715&current=temperature_2m',
    );
    final response = await http.get(uri).timeout(const Duration(seconds: 8));
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return (data['current']['temperature_2m'] as num).toDouble();
    }
    return null;
  } catch (_) {
    return null;
  }
});
