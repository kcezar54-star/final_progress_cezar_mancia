import 'weather_data.dart';

class HistoricalRecord {
  final int? id;
  final DateTime timestamp;
  final String stationName;
  final String apiSource;
  final double latitude;
  final double longitude;
  final double currentTemp;
  final double currentHumidity;
  final double currentWindSpeed;
  final double currentSolarRadiation;
  final double currentPressure;
  final double todaysEt0;
  final double sevenDayPredictionTotal;
  final double averageTemp;

  HistoricalRecord({
    this.id,
    required this.timestamp,
    required this.stationName,
    required this.apiSource,
    required this.latitude,
    required this.longitude,
    required this.currentTemp,
    required this.currentHumidity,
    required this.currentWindSpeed,
    required this.currentSolarRadiation,
    required this.currentPressure,
    required this.todaysEt0,
    required this.sevenDayPredictionTotal,
    required this.averageTemp,
  });

  factory HistoricalRecord.fromMap(Map<String, dynamic> map) {
    return HistoricalRecord(
      id: map['id'] as int?,
      timestamp: DateTime.parse(map['timestamp'] as String),
      stationName: map['station_name'] as String? ?? 'Station',
      apiSource: map['api_source'] as String? ?? 'Unknown',
      latitude: (map['latitude'] as num).toDouble(),
      longitude: (map['longitude'] as num).toDouble(),
      currentTemp: (map['current_temp'] as num).toDouble(),
      currentHumidity: (map['current_humidity'] as num).toDouble(),
      currentWindSpeed: (map['current_wind_speed'] as num).toDouble(),
      currentSolarRadiation: (map['current_solar_radiation'] as num).toDouble(),
      currentPressure: (map['current_pressure'] as num).toDouble(),
      todaysEt0: (map['todays_et0'] as num).toDouble(),
      sevenDayPredictionTotal: (map['seven_day_prediction_total'] as num).toDouble(),
      averageTemp: (map['average_temp'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'timestamp': timestamp.toUtc().toIso8601String(),
      'station_name': stationName,
      'api_source': apiSource,
      'latitude': latitude,
      'longitude': longitude,
      'current_temp': currentTemp,
      'current_humidity': currentHumidity,
      'current_wind_speed': currentWindSpeed,
      'current_solar_radiation': currentSolarRadiation,
      'current_pressure': currentPressure,
      'todays_et0': todaysEt0,
      'seven_day_prediction_total': sevenDayPredictionTotal,
      'average_temp': averageTemp,
    };
  }

  factory HistoricalRecord.fromWeatherData(
    WeatherData weatherData,
    String stationName,
    double latitude,
    double longitude,
  ) {
    return HistoricalRecord(
      timestamp: weatherData.updateTime,
      stationName: stationName,
      apiSource: weatherData.apiSource,
      latitude: latitude,
      longitude: longitude,
      currentTemp: weatherData.currentTemp,
      currentHumidity: weatherData.currentHumidity,
      currentWindSpeed: weatherData.currentWindSpeed,
      currentSolarRadiation: weatherData.currentSolarRadiation,
      currentPressure: weatherData.currentPressure,
      todaysEt0: weatherData.todaysEt0,
      sevenDayPredictionTotal: weatherData.sevenDayPredictionTotal,
      averageTemp: weatherData.averageTemp,
    );
  }
}
