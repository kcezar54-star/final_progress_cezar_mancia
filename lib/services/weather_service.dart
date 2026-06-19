import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/app_settings.dart';
import '../models/weather_data.dart';
import 'penman_estimator.dart';

class WeatherService {
  static Future<WeatherData> fetchWeather(UserSettings settings) async {
    final useOpenWeather = settings.apiKey.isNotEmpty;
    final nasaSolar = await _fetchNasaPowerSolar(settings.latitude, settings.longitude);

    double currentTemp = 0;
    double currentWind = 0;
    double currentHumidity = 0;
    double currentPressure = 0;
    double currentSolar = 0;
    List<DailyData> dailyData = [];
    String apiSource = 'NASA POWER';

    if (useOpenWeather) {
      final url = Uri.https(
        'api.openweathermap.org',
        '/data/2.5/onecall',
        {
          'lat': settings.latitude.toString(),
          'lon': settings.longitude.toString(),
          'exclude': 'minutely,alerts',
          'units': 'metric',
          'appid': settings.apiKey,
        },
      );

      final response = await http.get(url);
      if (response.statusCode != 200) {
        throw Exception('OpenWeather failed: ${response.statusCode}');
      }

      final json = jsonDecode(response.body);
      final current = json['current'] ?? {};
      final daily = json['daily'] ?? [];

      currentTemp = _toDouble(current['temp']);
      currentWind = _toDouble(current['wind_speed']);
      currentHumidity = _toDouble(current['humidity']);
      currentPressure = _toDouble(current['pressure']);
      currentSolar = nasaSolar[_formatNasaDate(DateTime.now().toUtc())] ?? 0;
      apiSource = 'OpenWeather + NASA POWER';

      for (int i = 0; i < daily.length; i++) {
        final dailyEntry = daily[i] as Map<String, dynamic>;
        final date = DateTime.fromMillisecondsSinceEpoch(_toInt(dailyEntry['dt']) * 1000, isUtc: true);
        final temps = dailyEntry['temp'] ?? {};
        final maxTemp = _toDouble(temps['max']);
        final minTemp = _toDouble(temps['min']);
        final tempAvg = (maxTemp + minTemp) / 2.0;
        final rainChance = _toDouble(dailyEntry['pop']) * 100.0;
        final solarRadiation = nasaSolar[_formatNasaDate(date.toUtc())] ?? 0;
        final et0Estimate = PenmanEstimator.estimateEt0(
          airTemperatureC: tempAvg,
          humidityPercent: currentHumidity,
          windSpeedMs: currentWind,
          solarRadiationWm2: solarRadiation,
          pressureKpa: currentPressure / 10.0,
        );

        dailyData.add(DailyData(
          date: date,
          et0: et0Estimate,
          temperature: tempAvg,
          humidity: currentHumidity,
          windSpeed: currentWind,
          rainChance: rainChance,
          solarRadiation: solarRadiation,
          isPrediction: i >= 5,
        ));
      }
    } else {
      final url = Uri.parse(
        'https://api.open-meteo.com/v1/forecast'
        '?latitude=${settings.latitude}&longitude=${settings.longitude}'
        '&current=temperature_2m,relative_humidity_2m,wind_speed_10m,surface_pressure'
        '&daily=temperature_2m_max,temperature_2m_min,et0_fao_evapotranspiration,precipitation_probability_max'
        '&timezone=UTC',
      );

      final response = await http.get(url);
      if (response.statusCode != 200) {
        throw Exception('Open-Meteo failed: ${response.statusCode}');
      }

      final json = jsonDecode(response.body);
      final current = json['current'] ?? {};
      final daily = json['daily'] ?? {};

      final times = List<String>.from(daily['time'] ?? []);
      final tempsMax = List.from(daily['temperature_2m_max'] ?? []);
      final tempsMin = List.from(daily['temperature_2m_min'] ?? []);
      final et0List = List.from(daily['et0_fao_evapotranspiration'] ?? []);
      final rainChance = List.from(daily['precipitation_probability_max'] ?? []);

      currentTemp = _toDouble(current['temperature_2m']);
      currentWind = _toDouble(current['wind_speed_10m']);
      currentHumidity = _toDouble(current['relative_humidity_2m']);
      currentPressure = _toDouble(current['surface_pressure']);
      currentSolar = nasaSolar[_formatNasaDate(DateTime.now().toUtc())] ?? 0;
      apiSource = 'Open-Meteo + NASA POWER';

      for (int i = 0; i < times.length; i++) {
        final date = DateTime.parse(times[i]).toUtc();
        final maxTemp = _toDouble(tempsMax[i]);
        final minTemp = _toDouble(tempsMin[i], defaultValue: maxTemp);
        final tempAvg = (maxTemp + minTemp) / 2.0;
        final solarRadiation = nasaSolar[_formatNasaDate(date)] ?? 0;
        final et0Value = _toDouble(et0List[i]);

        dailyData.add(DailyData(
          date: date,
          et0: et0Value > 0 ? et0Value : PenmanEstimator.estimateEt0(
            airTemperatureC: tempAvg,
            humidityPercent: currentHumidity,
            windSpeedMs: currentWind,
            solarRadiationWm2: solarRadiation,
            pressureKpa: currentPressure / 1000.0,
          ),
          temperature: tempAvg,
          humidity: currentHumidity,
          windSpeed: currentWind,
          rainChance: _toDouble(rainChance[i]),
          solarRadiation: solarRadiation,
          isPrediction: i >= 5,
        ));
      }
    }

    final todaysEt0 = dailyData.isNotEmpty ? dailyData[0].et0 : 0.0;
    final sevenDayPredictionTotal = dailyData.fold<double>(0.0, (prev, DailyData entry) => prev + entry.et0);
    final averageTemp = dailyData.isNotEmpty
        ? dailyData.map((d) => d.temperature).reduce((a, b) => a + b) / dailyData.length
        : currentTemp;

    return WeatherData(
      locationName: 'Station (${settings.latitude.toStringAsFixed(2)}, ${settings.longitude.toStringAsFixed(2)})',
      apiSource: apiSource,
      updateTime: DateTime.now().toUtc(),
      currentTemp: currentTemp,
      currentWindSpeed: currentWind,
      currentHumidity: currentHumidity,
      currentSolarRadiation: currentSolar,
      currentPressure: currentPressure,
      todaysEt0: todaysEt0,
      sevenDayPredictionTotal: sevenDayPredictionTotal,
      averageTemp: averageTemp,
      dailyData: dailyData,
    );
  }

  static Future<Map<String, double>> _fetchNasaPowerSolar(double latitude, double longitude) async {
    final now = DateTime.now().toUtc();
    final start = now.subtract(const Duration(days: 2));
    final end = now.add(const Duration(days: 7));
    final startDate = _formatNasaDate(start);
    final endDate = _formatNasaDate(end);

    final url = Uri.https('power.larc.nasa.gov', '/api/temporal/daily/point', {
      'parameters': 'ALLSKY_SFC_SW_DWN',
      'community': 'ag',
      'longitude': longitude.toString(),
      'latitude': latitude.toString(),
      'start': startDate,
      'end': endDate,
      'format': 'JSON',
      'time-standard': 'UTC',
    });

    final response = await http.get(url);
    if (response.statusCode != 200) {
      return {};
    }

    final json = jsonDecode(response.body);
    final records = json['properties']?['parameter']?['ALLSKY_SFC_SW_DWN'] as Map<String, dynamic>?;
    if (records == null) {
      return {};
    }

    return records.map((key, value) => MapEntry(key, _toDouble(value)));
  }

  static String _formatNasaDate(DateTime date) {
    return '${date.year.toString().padLeft(4, '0')}'
        '${date.month.toString().padLeft(2, '0')}'
        '${date.day.toString().padLeft(2, '0')}';
  }

  static double _toDouble(dynamic value, {double defaultValue = 0.0}) {
    if (value == null) return defaultValue;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString()) ?? defaultValue;
  }

  static int _toInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    return int.tryParse(value.toString()) ?? 0;
  }
}
