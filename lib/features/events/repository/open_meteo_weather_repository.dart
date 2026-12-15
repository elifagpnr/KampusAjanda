import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../models/weather_info.dart';
import 'weather_repository.dart';

/// WeatherRepository'nin Open-Meteo ile çalışan hali (Zeynep).
/// Open-Meteo ücretsiz ve anahtarsız; en fazla 16 gün ilerisini tahmin eder.
class OpenMeteoWeatherRepository implements WeatherRepository {
  OpenMeteoWeatherRepository({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  // YTÜ Davutpaşa Kampüsü
  static const _lat = 41.025;
  static const _lon = 28.889;

  @override
  Future<WeatherInfo> getForecast(DateTime time) async {
    final uri = Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': '$_lat',
      'longitude': '$_lon',
      'hourly': 'temperature_2m,precipitation_probability',
      'timezone': 'Europe/Istanbul', // saatler İstanbul saatiyle gelsin
      'forecast_days': '16',
    });

    // 5 saniyede cevap gelmezse vazgeç (ekranda kutu gizlenir).
    final res = await _client.get(uri).timeout(const Duration(seconds: 5));
    if (res.statusCode != 200) {
      throw Exception('Open-Meteo hata kodu: ${res.statusCode}');
    }

    // Cevap: {"hourly": {"time": ["2026-12-21T19:00", ...],
    //                    "temperature_2m": [12.3, ...],
    //                    "precipitation_probability": [10, ...]}}
    final json = jsonDecode(res.body) as Map<String, dynamic>;
    final hourly = json['hourly'] as Map<String, dynamic>;
    final times = List<String>.from(hourly['time'] as List);

    // Etkinliğin saatini listedeki biçime çevir: 2026-12-21T19:00
    final key = '${time.year.toString().padLeft(4, '0')}-'
        '${time.month.toString().padLeft(2, '0')}-'
        '${time.day.toString().padLeft(2, '0')}T'
        '${time.hour.toString().padLeft(2, '0')}:00';
    final i = times.indexOf(key);
    if (i == -1) throw Exception('Bu tarih için tahmin yok (16 günden uzak olabilir).');

    // Aynı sıradaki (i) sıcaklık ve yağmur ihtimali, o saatin değerleri.
    return WeatherInfo(
      temperature: (hourly['temperature_2m'][i] as num).toDouble(),
      rainProbability: (hourly['precipitation_probability'][i] as num? ?? 0).round(),
    );
  }
}
