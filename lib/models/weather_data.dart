class DailyData {
  final DateTime date;
  final double et0;
  final double solarRadiation;
  final double temperature;
  final double humidity;
  final double windSpeed;
  final double rainChance;
  final bool isPrediction;

  DailyData({
    required this.date,
    required this.et0,
    required this.solarRadiation,
    required this.temperature,
    required this.humidity,
    required this.windSpeed,
    required this.rainChance,
    required this.isPrediction,
  });
}

class WeatherData {
  final String locationName;
  final String apiSource;
  final DateTime updateTime;
  final double currentTemp;
  final double currentWindSpeed;
  final double currentHumidity;
  final double currentSolarRadiation;
  final double currentPressure;

  final double todaysEt0;
  final double sevenDayPredictionTotal;
  final double averageTemp;

  final List<DailyData> dailyData;

  WeatherData({
    required this.locationName,
    required this.apiSource,
    required this.updateTime,
    required this.currentTemp,
    required this.currentWindSpeed,
    required this.currentHumidity,
    required this.currentSolarRadiation,
    required this.currentPressure,
    required this.todaysEt0,
    required this.sevenDayPredictionTotal,
    required this.averageTemp,
    required this.dailyData,
  });
}
