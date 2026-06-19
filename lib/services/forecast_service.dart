import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather_data.dart';
import 'penman_estimator.dart';

class ForecastService {
  /// Fetch daily forecast for [days] days (including today) from Open-Meteo.
  /// Returns a list of DailyData with isPrediction=true.
  static Future<List<DailyData>> fetchOpenMeteoForecast(
    double latitude,
    double longitude, {
    int days = 14,
  }) async {
    final url = Uri.parse(
      'https://api.open-meteo.com/v1/forecast'
      '?latitude=$latitude&longitude=$longitude'
      '&daily=temperature_2m_max,temperature_2m_min,et0_fao_evapotranspiration,precipitation_probability_max'
      '&timezone=UTC&forecast_days=$days&models=best_match',
    );

    final response = await http.get(url);
    if (response.statusCode != 200) {
      throw Exception('Open-Meteo forecast failed (${response.statusCode})');
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    final daily = json['daily'] as Map<String, dynamic>? ?? {};
    final times = List<String>.from(daily['time'] ?? []);
    final tempsMax = List.from(daily['temperature_2m_max'] ?? []);
    final tempsMin = List.from(daily['temperature_2m_min'] ?? []);
    final et0List = List.from(daily['et0_fao_evapotranspiration'] ?? []);
    final rainChance = List.from(daily['precipitation_probability_max'] ?? []);

    final results = <DailyData>[];
    for (var i = 0; i < times.length; i++) {
      final date = DateTime.parse(times[i]).toUtc();
      final maxT = (tempsMax.length > i) ? _toDouble(tempsMax[i]) : 0.0;
      final minT = (tempsMin.length > i) ? _toDouble(tempsMin[i]) : maxT;
      final tempAvg = (maxT + minT) / 2.0;
      final et0Val = (et0List.length > i) ? _toDouble(et0List[i]) : -1.0;
      final pr = (rainChance.length > i) ? _toDouble(rainChance[i]) : 0.0;

      final et0 = et0Val > 0
          ? et0Val
          : PenmanEstimator.estimateEt0(
              airTemperatureC: tempAvg,
              humidityPercent: 50.0,
              windSpeedMs: 2.0,
              solarRadiationWm2: 200.0,
              pressureKpa: 101.3,
            );

      results.add(DailyData(
        date: date,
        et0: et0,
        solarRadiation: 0.0,
        temperature: tempAvg,
        humidity: 50.0,
        windSpeed: 2.0,
        rainChance: pr,
        isPrediction: true,
      ));
    }

    return results;
  }

  static double _toDouble(dynamic v, {double fallback = 0.0}) {
    if (v == null) return fallback;
    if (v is num) return v.toDouble();
    return double.tryParse(v.toString()) ?? fallback;
  }
}
