import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../models/app_settings.dart';
import '../../models/weather_data.dart';
import '../../services/report_export.dart';
import '../../widgets/half_gauge.dart';

class OverviewTab extends StatelessWidget {
  final WeatherData data;
  final List<WeatherAlert> activeAlerts;
  final Duration refreshCountdown;

  const OverviewTab({
    Key? key,
    required this.data,
    required this.activeAlerts,
    required this.refreshCountdown,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16.0),
      children: [
        _buildRefreshStatus(),
        const SizedBox(height: 12),
        _buildKPIHeader(),
        const SizedBox(height: 16),
        _buildVisualChartCard(),
        const SizedBox(height: 16),
        _buildDialStatusGrid(),
        const SizedBox(height: 16),
        _buildAlertsConsole(),
        const SizedBox(height: 16),
        _buildReportsModule(context),
        const SizedBox(height: 32),
      ],
    );
  }

  Widget _buildRefreshStatus() {
    final hours = refreshCountdown.inHours.toString().padLeft(2, '0');
    final minutes = (refreshCountdown.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (refreshCountdown.inSeconds % 60).toString().padLeft(2, '0');
    final statusText = refreshCountdown > Duration.zero
        ? 'Next refresh in $hours:$minutes:$seconds'
        : 'Refreshing now...';

    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        statusText,
        style: const TextStyle(fontSize: 13, color: Colors.black54),
      ),
    );
  }

  Widget _buildKPIHeader() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _cardKPI(
                icon: Icons.brightness_6,
                iconColor: Colors.blueAccent,
                title: "TODAY'S ET₀",
                value: "${data.todaysEt0.toStringAsFixed(1)} mm",
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _cardKPI(
                icon: Icons.thermostat,
                iconColor: Colors.blueAccent,
                title: "AVERAGE TEMP",
                value: "${data.averageTemp.toStringAsFixed(1)} °C",
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _cardKPI(
          icon: Icons.show_chart,
          iconColor: Colors.blueAccent,
          title: "7-DAY AVG PREDICTION",
          value: "",
          fullWidth: true,
        ),
      ],
    );
  }

  Widget _cardKPI(
      {required IconData icon,
      required Color iconColor,
      required String title,
      required String value,
      bool fullWidth = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 3))
        ],
      ),
      child: Row(
        mainAxisAlignment:
            fullWidth ? MainAxisAlignment.center : MainAxisAlignment.start,
        children: [
          Icon(icon, color: iconColor, size: 30),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey)),
              const SizedBox(height: 4),
              Text(value,
                  style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildVisualChartCard() {
    List<BarChartGroupData> barGroups = [];
    double maxEt = 0;

    for (int i = 0; i < data.dailyData.length; i++) {
      final daily = data.dailyData[i];
      if (daily.et0 > maxEt) maxEt = daily.et0;

      barGroups.add(
        BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(
              toY: daily.et0,
              color: daily.isPrediction
                  ? Colors.lightBlueAccent.withOpacity(0.4)
                  : Colors.blueAccent,
              width: 10,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(3)),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8)
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'EVAPORATION & WEATHER (LAST 14 DAYS & PREDICTIONS)',
            style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: Colors.black54),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 200,
            child: BarChart(
              BarChartData(
                maxY: maxEt + 2,
                barGroups: barGroups,
                titlesData: FlTitlesData(
                  topTitles:
                      AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles:
                      AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        int index = value.toInt();
                        if (index < 0 || index >= data.dailyData.length)
                          return const SizedBox.shrink();
                        if (index % 3 != 0) return const SizedBox.shrink();
                        final date = data.dailyData[index].date;
                        return Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: Text('${date.day}/${date.month}',
                              style: const TextStyle(
                                  fontSize: 9, color: Colors.grey)),
                        );
                      },
                    ),
                  ),
                ),
                gridData: FlGridData(show: true, drawVerticalLine: false),
                borderData: FlBorderData(show: false),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(width: 10, height: 10, color: Colors.blueAccent),
              const SizedBox(width: 4),
              const Text('Actual data', style: TextStyle(fontSize: 11)),
              const SizedBox(width: 16),
              Container(
                  width: 10,
                  height: 10,
                  color: Colors.lightBlueAccent.withOpacity(0.4)),
              const SizedBox(width: 4),
              const Text('Predicted data', style: TextStyle(fontSize: 11)),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildDialStatusGrid() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8)
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'CURRENT ENVIRONMENTAL STATUS',
            style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: Colors.black54),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              HalfGauge(
                  value: data.currentTemp,
                  min: 10,
                  max: 45,
                  label: 'Temperature',
                  unit: '°C'),
              HalfGauge(
                  value: data.currentWindSpeed,
                  min: 0,
                  max: 20,
                  label: 'Wind Speed',
                  unit: 'm/s'),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              HalfGauge(
                  value: data.currentHumidity,
                  min: 0,
                  max: 100,
                  label: 'Humidity',
                  unit: '%'),
                    HalfGauge(
                  value: data.currentPressure,
                  min: 900,
                  max: 1100,
                  label: 'Pressure',
                  unit: 'hPa'),
            ],
          ),
          const Divider(height: 32),
          const Text(
            'Warm, humid, partly cloudy to partly sunny weather with light-to-moderate winds. Possible chance of afternoon clouds or isolated rain showers.',
            style: TextStyle(fontSize: 12, color: Colors.black54, height: 1.4),
            textAlign: TextAlign.center,
          )
        ],
      ),
    );
  }

  Widget _buildAlertsConsole() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8)
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('SYSTEM ALERTS & NOTIFICATIONS',
              style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: Colors.black54)),
          const SizedBox(height: 14),
          ...activeAlerts.map((alert) {
            final color = alert.severity == AlertSeverity.critical
                ? Colors.red
                : alert.severity == AlertSeverity.warning
                    ? Colors.orange
                    : Colors.blueAccent;
            final icon = alert.severity == AlertSeverity.critical
                ? Icons.warning_amber_rounded
                : alert.severity == AlertSeverity.warning
                    ? Icons.report_problem
                    : Icons.info_outline;
            return Column(
              children: [
                _alertLine(icon, color, '${alert.title}: ${alert.subtitle}'),
                const SizedBox(height: 10),
              ],
            );
          }).toList(),
          const SizedBox(height: 6),
          Text(
            'Last update: ${data.updateTime.hour.toString().padLeft(2, '0')}:${data.updateTime.minute.toString().padLeft(2, '0')}',
            style: const TextStyle(fontSize: 11, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _alertLine(IconData icon, Color color, String text) {
    return Row(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 8),
        Expanded(
            child: Text(text,
                style: const TextStyle(fontSize: 13, color: Colors.black87))),
      ],
    );
  }

  Widget _buildReportsModule(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8)
        ],
      ),
      child: Column(
        children: [
          const Align(
            alignment: Alignment.centerLeft,
            child: Text('QUICK REPORTS & EXPORTS',
                style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Colors.black54)),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(
                  0xFF3F51B5), // Dark indigo matching exact visual design
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 50),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () async {
              await _downloadCsv(context);
            },
            child: const Text('[DOWNLOAD REPORTS (CSV)]',
                style:
                    TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0.5)),
          ),
          const SizedBox(height: 8),
          const Text(
            '(Historical data includes specific FAO-56 input variables)',
            style: TextStyle(fontSize: 11, color: Colors.grey),
          )
        ],
      ),
    );
  }

  String _escapeCsv(String value) {
    final escaped = value.replaceAll('"', '""');
    if (escaped.contains(',') || escaped.contains('"') || escaped.contains('\n')) {
      return '"$escaped"';
    }
    return escaped;
  }

  String _buildCsv() {
    final List<List<String>> header = [
      ['Location', data.locationName],
      ['Source', data.apiSource],
      ['Updated', data.updateTime.toIso8601String()],
      ['Current temperature', data.currentTemp.toStringAsFixed(2)],
      ['Current humidity', data.currentHumidity.toStringAsFixed(1)],
      ['Current wind speed', data.currentWindSpeed.toStringAsFixed(1)],
      ['Current solar radiation', data.currentSolarRadiation.toStringAsFixed(1)],
      const <String>[],
      ['Date', 'ET0 (mm)', 'Solar radiation (W/m²)', 'Temperature (°C)', 'Humidity (%)', 'Wind speed (m/s)', 'Rain chance (%)', 'Predicted'],
    ];

    final rows = header
        .map((row) => row.map(_escapeCsv).join(','))
        .join('\n');

    final dailyRows = data.dailyData.map((daily) {
      return [
        '${daily.date.year}-${daily.date.month.toString().padLeft(2, '0')}-${daily.date.day.toString().padLeft(2, '0')}',
        daily.et0.toStringAsFixed(2),
        daily.solarRadiation.toStringAsFixed(1),
        daily.temperature.toStringAsFixed(1),
        daily.humidity.toStringAsFixed(1),
        daily.windSpeed.toStringAsFixed(1),
        daily.rainChance.toStringAsFixed(1),
        daily.isPrediction ? 'Yes' : 'No',
      ].map(_escapeCsv).join(',');
    }).join('\n');

    return '$rows\n$dailyRows';
  }

  Future<void> _downloadCsv(BuildContext context) async {
    final csv = _buildCsv();
    final fileName = 'evaporation_report_${DateTime.now().toIso8601String()}.csv';

    try {
      await downloadCsv(fileName, csv);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Report downloaded: $fileName')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Download failed: $e')),
        );
      }
    }
  }
}
