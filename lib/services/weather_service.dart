import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/weather.dart';

Future<Weather> fetchWeather() async {
  final uri = Uri.https('api.open-meteo.com', '/v1/forecast', {
    'latitude': '31.2001',
    'longitude': '29.9187',
    'current': 'temperature_2m,relative_humidity_2m,wind_speed_10m',
    'timezone': 'Africa/Cairo',
  });
  final response = await http.get(uri).timeout(const Duration(seconds: 12));
  if (response.statusCode != 200) {
    throw http.ClientException('Weather request failed.', uri);
  }

  return Weather.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
}
