import 'dart:math';

class PenmanEstimator {
  static double estimateEt0({
    required double airTemperatureC,
    required double humidityPercent,
    required double windSpeedMs,
    required double solarRadiationWm2,
    required double pressureKpa,
  }) {
    final T = airTemperatureC.clamp(-10.0, 50.0);
    final es = 0.6108 * exp((17.27 * T) / (T + 237.3));
    final ea = es * (humidityPercent.clamp(0, 100) / 100.0);
    final delta = 4098 * es / pow(T + 237.3, 2);
    final gamma = 0.000665 * pressureKpa;
    final netRadiation = solarRadiationWm2 * 0.0864 * 0.77;
    final u2 = windSpeedMs.clamp(0.5, 10.0);
    final vpd = (es - ea).clamp(0.05, 3.0);

    final numerator = 0.408 * delta * netRadiation +
        gamma * (900.0 / (T + 273.0)) * u2 * vpd;
    final denominator = delta + gamma * (1.0 + 0.34 * u2);
    final et0 = denominator > 0 ? numerator / denominator : 0.0;
    return et0.isFinite ? double.parse(et0.toStringAsFixed(2)) : 0.0;
  }
}
