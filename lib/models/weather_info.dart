/// Open-Meteo'dan gelen hava durumu, sadece açık hava etkinliklerinde
/// (ekran 7.1). Tahmin değiştiği için saklanmaz.
class WeatherInfo {
  const WeatherInfo({
    required this.temperature,
    required this.rainProbability,
  });

  final double temperature; // °C
  final int rainProbability; // %
}
