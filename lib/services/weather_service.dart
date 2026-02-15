import 'dart:async';
import '../core/api_client.dart';
import '../core/secrets.dart';

class WeatherService {
  final ApiClient _client;

  WeatherService([ApiClient? client]) : _client = client ?? ApiClient();

  /// Fetch current weather from OpenWeatherMap for given lat/lon.
  Future<Map<String, dynamic>?> fetchCurrentWeather(
    double lat,
    double lon,
  ) async {
    try {
      final url = 'https://api.openweathermap.org/data/2.5/weather';
      final resp = await _client.get(
        url,
        params: {
          'lat': lat,
          'lon': lon,
          'appid': Secrets.openWeatherApiKey,
          'units': 'metric',
        },
      );

      if (resp.statusCode == 200) {
        final data = resp.data as Map<String, dynamic>;
        final temp = data['main']?['temp']?.toString();
        final desc =
            (data['weather'] as List?)?.first?['description'] as String?;
        return {'temp': temp ?? '', 'description': desc ?? ''};
      }
    } catch (e) {
      // ignore errors and return null
    }
    return null;
  }
}
