class UserProfile {
  final int? id;
  final String name;
  final String email;
  final String password;
  final String stationName;
  final double latitude;
  final double longitude;
  final String predictionModel;
  final String apiKey;
  final String updateInterval;
  final DateTime createdAt;

  UserProfile({
    this.id,
    required this.name,
    required this.email,
    required this.password,
    required this.stationName,
    required this.latitude,
    required this.longitude,
    this.predictionModel = 'FAO-56 Penman-Monteith',
    this.apiKey = '',
    this.updateInterval = 'Daily',
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      id: map['id'] as int?,
      name: map['name'] as String? ?? '',
      email: map['email'] as String? ?? '',
      password: map['password'] as String? ?? '',
      stationName: map['station_name'] as String? ?? '',
      latitude: map['latitude'] as double? ?? (map['latitude'] as num).toDouble(),
      longitude: map['longitude'] as double? ?? (map['longitude'] as num).toDouble(),
      predictionModel: map['prediction_model'] as String? ?? 'FAO-56 Penman-Monteith',
      apiKey: map['api_key'] as String? ?? '',
      updateInterval: map['update_interval'] as String? ?? 'Daily',
      createdAt: DateTime.parse(map['created_at'] as String? ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'password': password,
      'station_name': stationName,
      'latitude': latitude,
      'longitude': longitude,
      'unit_preference': 'Metric',
      'prediction_model': predictionModel,
      'radiation_method': 'NASA POWER',
      'api_key': apiKey,
      'update_interval': updateInterval,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
