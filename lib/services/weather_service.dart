import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather.dart';

/// Live OpenWeatherMap forecast service. Coordinates are always supplied by
/// LocationService; there is intentionally no default city.
class WeatherService {
  static const String baseUrl = 'https://api.openweathermap.org/data/2.5/forecast';

  // Replace this before production, preferably by moving the request behind
  // a backend or injecting the key with --dart-define.
  static const String apiKey = '63259e8886cbe4d575c24358fb860b1b';

  Future<WeatherForecast> getForecast({
    required String lat,
    required String lon,
  }) async {
    final uri = Uri.parse('$baseUrl?lat=$lat&lon=$lon&appid=$apiKey&units=metric');
    final response = await http.get(uri).timeout(const Duration(seconds: 15));

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      return WeatherForecast.fromJson(json);
    }
    throw WeatherServiceException('Weather service returned ${response.statusCode}');
  }
}

class WeatherServiceException implements Exception {
  final String message;
  WeatherServiceException(this.message);
  @override
  String toString() => message;
}
