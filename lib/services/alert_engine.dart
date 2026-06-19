import '../models/app_settings.dart';
import '../models/weather_data.dart';

class AlertEngine {
  static List<WeatherAlert> generateAlerts(
    WeatherData data,
    AlertConfig config,
  ) {
    final alerts = <WeatherAlert>[];
    final now = DateTime.now();

    // ET0 Threshold Check: Critical > Moderate > Normal
    if (data.todaysEt0 >= config.criticalEtThreshold) {
      alerts.add(WeatherAlert(
        severity: AlertSeverity.critical,
        title: 'CRITICAL: Immediate Irrigation Required',
        subtitle:
            'ET₀ ${data.todaysEt0.toStringAsFixed(1)} mm exceeds critical threshold ${config.criticalEtThreshold.toStringAsFixed(1)} mm.',
        timestamp: now,
        action: config.irrigationEnabled
            ? 'Start irrigation schedule immediately.'
            : 'Review irrigation settings.',
      ));
    } else if (data.todaysEt0 >= config.moderateEtThreshold) {
      alerts.add(WeatherAlert(
        severity: AlertSeverity.warning,
        title: 'MODERATE: Planned Irrigation Recommended',
        subtitle:
            'ET₀ ${data.todaysEt0.toStringAsFixed(1)} mm exceeds moderate threshold ${config.moderateEtThreshold.toStringAsFixed(1)} mm.',
        timestamp: now,
        action: 'Plan irrigation for optimal conditions.',
      ));
    } else if (data.todaysEt0 >= config.normalEtThreshold) {
      alerts.add(WeatherAlert(
        severity: AlertSeverity.info,
        title: 'NORMAL: Monitor Soil Moisture',
        subtitle:
            'ET₀ ${data.todaysEt0.toStringAsFixed(1)} mm is within normal range (${config.normalEtThreshold.toStringAsFixed(1)}-${config.moderateEtThreshold.toStringAsFixed(1)} mm).',
        timestamp: now,
        action: 'Continue regular monitoring.',
      ));
    }

    if (data.currentTemp >= config.warmTempThreshold) {
      alerts.add(WeatherAlert(
        severity: AlertSeverity.warning,
        title: 'Warm Conditions Detected',
        subtitle:
            'Current temperature ${data.currentTemp.toStringAsFixed(1)}°C is above warning threshold ${config.warmTempThreshold.toStringAsFixed(1)}°C.',
        timestamp: now,
        action: 'Monitor crop stress and avoid peak sun irrigation.',
      ));
    }

    if (data.dailyData.isNotEmpty) {
      final nextRainChance = data.dailyData.first.rainChance;
      if (nextRainChance >= 60) {
        alerts.add(WeatherAlert(
          severity: AlertSeverity.info,
          title: 'High Rain Probability',
          subtitle: 'Rain chance is ${nextRainChance.toStringAsFixed(0)}% today.',
          timestamp: now,
          action: 'Delay irrigation until after rain clears.',
        ));
      }
    }

    final dryDays = data.dailyData.where((day) => day.et0 > config.criticalEtThreshold).length;
    if (dryDays >= 3) {
      alerts.add(WeatherAlert(
        severity: AlertSeverity.warning,
        title: 'Extended Dry Spell',
        subtitle: 'ET₀ stays above critical threshold for $dryDays days in a row.',
        timestamp: now,
        action: 'Plan extra water supply for the next cycle.',
      ));
    }

    if (alerts.isEmpty) {
      alerts.add(WeatherAlert(
        severity: AlertSeverity.info,
        title: 'No immediate alerts',
        subtitle: 'Weather and ET₀ remain within configured thresholds.',
        timestamp: now,
        action: 'Continue monitoring with the current alert profile.',
      ));
    }

    return alerts;
  }
}
