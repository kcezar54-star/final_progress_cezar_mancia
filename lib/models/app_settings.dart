enum AlertSeverity { critical, warning, info }

class WeatherAlert {
  final AlertSeverity severity;
  final String title;
  final String subtitle;
  final DateTime timestamp;
  final String action;

  WeatherAlert({
    required this.severity,
    required this.title,
    required this.subtitle,
    required this.timestamp,
    required this.action,
  });
}

class AlertConfig {
  double criticalEtThreshold;
  double moderateEtThreshold;
  double normalEtThreshold;
  double warmTempThreshold;
  String sensitivity;
  bool emailNotification;
  bool pushNotification;
  bool irrigationEnabled;

  AlertConfig({
    this.criticalEtThreshold = 5.5,
    this.moderateEtThreshold = 3.5,
    this.normalEtThreshold = 1.5,
    this.warmTempThreshold = 30.0,
    this.sensitivity = 'High',
    this.emailNotification = true,
    this.pushNotification = true,
    this.irrigationEnabled = true,
  });

  AlertConfig copyWith({
    double? criticalEtThreshold,
    double? moderateEtThreshold,
    double? normalEtThreshold,
    double? warmTempThreshold,
    String? sensitivity,
    bool? emailNotification,
    bool? pushNotification,
    bool? irrigationEnabled,
  }) {
    return AlertConfig(
      criticalEtThreshold: criticalEtThreshold ?? this.criticalEtThreshold,
      moderateEtThreshold: moderateEtThreshold ?? this.moderateEtThreshold,
      normalEtThreshold: normalEtThreshold ?? this.normalEtThreshold,
      warmTempThreshold: warmTempThreshold ?? this.warmTempThreshold,
      sensitivity: sensitivity ?? this.sensitivity,
      emailNotification: emailNotification ?? this.emailNotification,
      pushNotification: pushNotification ?? this.pushNotification,
      irrigationEnabled: irrigationEnabled ?? this.irrigationEnabled,
    );
  }
}

class UserSettings {
  String apiKey;
  String updateInterval;
  String predictionModel;
  double latitude;
  double longitude;

  UserSettings({
    this.apiKey = '',
    this.updateInterval = 'Daily',
    this.predictionModel = 'FAO-56 Penman-Monteith',
    this.latitude = 8.0,
    this.longitude = 122.0,
  });

  UserSettings copyWith({
    String? apiKey,
    String? updateInterval,
    String? predictionModel,
    double? latitude,
    double? longitude,
  }) {
    return UserSettings(
      apiKey: apiKey ?? this.apiKey,
      updateInterval: updateInterval ?? this.updateInterval,
      predictionModel: predictionModel ?? this.predictionModel,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }
}
