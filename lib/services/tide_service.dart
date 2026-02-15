import 'dart:async';
import '../core/api_client.dart';
import '../core/secrets.dart';

class TideService {
  final ApiClient _client;

  TideService([ApiClient? client]) : _client = client ?? ApiClient();

  /// Fetch simple tide summary using WorldTides API for lat/lon.
  /// Returns a short string summary (e.g., "High tide at 14:30").
  Future<String?> fetchTideSummary(double lat, double lon) async {
    try {
      final url = 'https://www.worldtides.info/api';
      final resp = await _client.get(
        url,
        params: {
          'heights': true,
          'lat': lat,
          'lon': lon,
          'key': Secrets.worldTidesApiKey,
        },
      );

      if (resp.statusCode == 200) {
        final data = resp.data as Map<String, dynamic>;
        // Try to use next predicted extreme or height
        if (data.containsKey('extremes') &&
            (data['extremes'] as List).isNotEmpty) {
          final first =
              (data['extremes'] as List).first as Map<String, dynamic>;
          final date = first['date'] as String? ?? '';
          final type = first['type'] as String? ?? '';
          return '$type at ${date.replaceFirst('T', ' ').split(":").sublist(0, 2).join(":")}';
        }

        if (data.containsKey('heights') &&
            (data['heights'] as List).isNotEmpty) {
          final h = (data['heights'] as List).first as Map<String, dynamic>;
          final time = h['dt']?.toString() ?? '';
          return 'Height: ${h['height']?.toString() ?? ''}m at $time';
        }
      }
    } catch (e) {
      // ignore errors
    }
    return null;
  }
}
