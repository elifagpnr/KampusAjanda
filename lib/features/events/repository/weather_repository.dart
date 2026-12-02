import '../../../models/weather_info.dart';

/// Hava durumu sözleşmesi (protokoller.md ile aynı).
/// Gerçek sınıf Open-Meteo API'si ile Zeynep tarafından yazılacak.
abstract class WeatherRepository {
  Future<WeatherInfo> getForecast(DateTime time);
}
