import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../models/weather_info.dart';
import 'open_meteo_weather_repository.dart';
import 'weather_repository.dart';

/// Uygulamanın her yerinde kullanılacak tek WeatherRepository.
final weatherRepositoryProvider = Provider<WeatherRepository>(
  (ref) => OpenMeteoWeatherRepository(),
);

/// Bir saatin hava durumu (ekran 7.1). Tahmin yoksa ya da internet yoksa null:
/// ekran o zaman hava kutusunu göstermez, hata vermez.
final weatherForTimeProvider = FutureProvider.family<WeatherInfo?, DateTime>(
  (ref, time) async {
    try {
      return await ref.watch(weatherRepositoryProvider).getForecast(time);
    } catch (_) {
      return null;
    }
  },
);
