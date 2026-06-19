import 'package:flutter/material.dart';
import '../../models/weather_data.dart';
import '../../widgets/prediction_chart.dart';
import '../../services/forecast_service.dart';
import '../../services/report_export.dart';

class PredictionsTab extends StatefulWidget {
  final double latitude;
  final double longitude;

  const PredictionsTab({super.key, required this.latitude, required this.longitude});

  @override
  State<PredictionsTab> createState() => _PredictionsTabState();
}

class _PredictionsTabState extends State<PredictionsTab> {
  final TextEditingController _dayController = TextEditingController(text: '14');
  bool loading = true;
  List<DailyData> forecast = [];

  @override
  void initState() {
    super.initState();
    _reloadForecast();
  }

  @override
  void dispose() {
    _dayController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFE8EEF3),
      padding: const EdgeInsets.all(20),
      child: SingleChildScrollView(
        child: Column(
          children: [

            /// CHART CARD
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    const Text(
                      'PREDICTED EVAPORATION & WEATHER TREND',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.black54,
                      ),
                    ),

                    const SizedBox(height: 20),

                    loading
                        ? const Center(child: CircularProgressIndicator())
                        : PredictionChart(series: forecast),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),
            _predictionPanel(),
          ],
        ),
      ),
    );
  }

  Widget _predictionPanel() {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'PREDICTION HORIZON',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 17,
              ),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _dayController,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _reloadForecast(),
              decoration: const InputDecoration(
                labelText: 'Forecast Days (1-14)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: _reloadForecast,
                    child: const Text('UPDATE FORECAST'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _exportForecastCsv,
                    child: const Text('EXPORT FORECAST CSV'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            const Text(
              'Enter a forecast horizon up to 14 days. The chart will update once you press UPDATE FORECAST or hit Enter.',
              style: TextStyle(color: Colors.black54, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _reloadForecast() async {
    final parsed = int.tryParse(_dayController.text) ?? 14;
    final days = parsed.clamp(1, 14);
    _dayController.text = days.toString();
    setState(() => loading = true);
    try {
      forecast = await ForecastService.fetchOpenMeteoForecast(widget.latitude, widget.longitude, days: days);
    } catch (e) {
      forecast = [];
    }
    setState(() => loading = false);
  }

  Future<void> _exportForecastCsv() async {
    final rows = [
      'date,et0,temperature,humidity,wind_speed,rain_chance',
      ...forecast.map((record) =>
          '${record.date.toIso8601String()},${record.et0.toStringAsFixed(2)},${record.temperature.toStringAsFixed(1)},${record.humidity.toStringAsFixed(0)},${record.windSpeed.toStringAsFixed(1)},${record.rainChance.toStringAsFixed(0)}'),
    ];
    final csv = rows.join('\n');
    final safeTimestamp = DateTime.now().toUtc().toIso8601String().replaceAll(':', '-');
    final fileName = 'forecast_$safeTimestamp.csv';
    try {
      await downloadCsv(fileName, csv);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Forecast CSV saved as $fileName')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to save forecast CSV.')),
        );
      }
    }
  }
}
