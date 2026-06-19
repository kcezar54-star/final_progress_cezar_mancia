import 'package:flutter/material.dart';
import '../../models/weather_data.dart';

class HistoricalTab extends StatelessWidget {
  final WeatherData data;
  const HistoricalTab({Key? key, required this.data}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final actualOnly = data.dailyData.where((d) => !d.isPrediction).toList();

    return ListView.builder(
      padding: const EdgeInsets.all(16.0),
      itemCount: actualOnly.length,
      itemBuilder: (context, index) {
        final item = actualOnly[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading:
                const Icon(Icons.history_toggle_off, color: Colors.blueAccent),
            title:
                Text('${item.date.day}/${item.date.month}/${item.date.year}'),
            subtitle: Text(
                'Temp: ${item.temperature.toStringAsFixed(1)}°C • Solar Rad: ${item.solarRadiation.toStringAsFixed(1)} W/m²'),
            trailing: Text(
              '${item.et0.toStringAsFixed(2)} mm',
              style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: Colors.teal),
            ),
          ),
        );
      },
    );
  }
}

class PredictionsTab extends StatelessWidget {
  final WeatherData data;
  const PredictionsTab({Key? key, required this.data}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final predictionsOnly =
        data.dailyData.where((d) => d.isPrediction).toList();

    return ListView.builder(
      padding: const EdgeInsets.all(16.0),
      itemCount: predictionsOnly.length,
      itemBuilder: (context, index) {
        final item = predictionsOnly[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: const Icon(Icons.online_prediction, color: Colors.teal),
            title: Text(
                'Forecast for ${item.date.day}/${item.date.month}/${item.date.year}'),
            subtitle: Text(
                'Expected Temperature: ${item.temperature.toStringAsFixed(1)}°C'),
            trailing: Text(
              '${item.et0.toStringAsFixed(2)} mm',
              style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: Colors.blueAccent),
            ),
          ),
        );
      },
    );
  }
}

class AlertsTab extends StatelessWidget {
  final WeatherData data;
  const AlertsTab({Key? key, required this.data}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16.0),
      children: [
        _buildNotificationCard(
          title: "Critical Irrigation Required (Field 3)",
          message:
              "FAO reference evaporation predictions are spiking above 5.5mm over the coming 48 hours.",
          icon: Icons.warning_amber_rounded,
          color: Colors.orangeAccent,
        ),
        _buildNotificationCard(
          title: "Sensor Diagnostics Synchronized",
          message:
              "All hardware coordinates successfully matched telemetry variables via Open-Meteo REST parameters.",
          icon: Icons.check_circle_outline,
          color: Colors.green,
        ),
      ],
    );
  }

  Widget _buildNotificationCard(
      {required String title,
      required String message,
      required IconData icon,
      required Color color}) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 30),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 14)),
                  const SizedBox(height: 6),
                  Text(message,
                      style: const TextStyle(
                          color: Colors.black54, fontSize: 12, height: 1.3)),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}

class SettingsTab extends StatelessWidget {
  final WeatherData data;
  const SettingsTab({Key? key, required this.data}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16.0),
      children: [
        const Text("STATION PREFERENCES",
            style:
                TextStyle(fontWeight: FontWeight.bold, color: Colors.black54)),
        const SizedBox(height: 8),
        Card(
          child: Column(
            children: [
              ListTile(
                title: const Text("Station Location"),
                subtitle: const Text("Rosario, Caraga, Philippines"),
                trailing: const Icon(Icons.map_outlined),
                onTap: () {},
              ),
              ListTile(
                title: const Text("Calculation Engine"),
                subtitle: const Text("FAO-56 Penman-Monteith Standard"),
                trailing: const Icon(Icons.settings_applications),
                onTap: () {},
              ),
            ],
          ),
        ),
      ],
    );
  }
}
