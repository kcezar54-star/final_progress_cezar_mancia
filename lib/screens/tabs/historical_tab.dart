import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../models/historical_record.dart';
import '../../services/history_database.dart';
import '../../services/report_export.dart';

class HistoricalTab extends StatefulWidget {
  const HistoricalTab({super.key});

  @override
  State<HistoricalTab> createState() => _HistoricalTabState();
}

class _HistoricalTabState extends State<HistoricalTab> {
  String selectedRange = '30 Days';
  bool loading = true;
  List<HistoricalRecord> records = [];

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    setState(() {
      loading = true;
    });
    records = await HistoryDatabase.instance.fetchRecentRecords(limit: 200);
    setState(() {
      loading = false;
    });
  }

  List<HistoricalRecord> get _filteredRecords {
    final days = selectedRange == '7 Days'
        ? 7
        : selectedRange == '90 Days'
            ? 90
            : 30;
    final cutoff = DateTime.now().toUtc().subtract(Duration(days: days));
    return records.where((record) => record.timestamp.isAfter(cutoff)).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFE8EEF3),
      padding: const EdgeInsets.all(20),
      child: loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Column(
                children: [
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
                            'HISTORICAL EVAPORATION TREND',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: Colors.black54,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Stored snapshots: ${_filteredRecords.length} for $selectedRange.',
                            style: const TextStyle(color: Colors.black87),
                          ),
                          const SizedBox(height: 20),
                          SizedBox(
                            height: 300,
                            child: _buildChart(),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: selectedRange,
                          decoration: const InputDecoration(
                            labelText: 'Date Range',
                            border: OutlineInputBorder(),
                          ),
                          items: const [
                            DropdownMenuItem(value: '7 Days', child: Text('7 Days')),
                            DropdownMenuItem(value: '30 Days', child: Text('30 Days')),
                            DropdownMenuItem(value: '90 Days', child: Text('90 Days')),
                          ],
                          onChanged: (value) {
                            setState(() {
                              selectedRange = value!;
                            });
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _exportCsv,
                          child: Text('DOWNLOAD ${selectedRange.toUpperCase()} CSV'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  _buildSummaryCards(),
                ],
              ),
            ),
    );
  }

  Widget _buildChart() {
    final filtered = _filteredRecords.reversed.toList();
    if (filtered.isEmpty) {
      return const Center(child: Text('No history available yet.'));
    }

    final maxEt0 = filtered.fold<double>(0.0, (prev, item) => item.todaysEt0 > prev ? item.todaysEt0 : prev);

    return BarChart(
      BarChartData(
        barGroups: filtered.asMap().entries.map((entry) {
          final index = entry.key;
          final record = entry.value;
          return BarChartGroupData(
            x: index,
            barRods: [
              BarChartRodData(
                toY: record.todaysEt0,
                color: Colors.blueAccent,
                width: 10,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(3)),
              ),
            ],
          );
        }).toList(),
        maxY: maxEt0 + 1.0,
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                final index = value.toInt();
                if (index < 0 || index >= filtered.length) return const SizedBox.shrink();
                if (index % 4 != 0) return const SizedBox.shrink();
                final date = filtered[index].timestamp;
                return Padding(
                  padding: const EdgeInsets.only(top: 6.0),
                  child: Text('${date.day}/${date.month}', style: const TextStyle(fontSize: 9, color: Colors.grey)),
                );
              },
            ),
          ),
        ),
        gridData: FlGridData(show: true, drawVerticalLine: false),
        borderData: FlBorderData(show: false),
      ),
    );
  }

  Widget _buildSummaryCards() {
    final filtered = _filteredRecords;
    final averageEt0 = filtered.isEmpty ? 0.0 : filtered.map((r) => r.todaysEt0).reduce((a, b) => a + b) / filtered.length;
    final averageTemp = filtered.isEmpty ? 0.0 : filtered.map((r) => r.currentTemp).reduce((a, b) => a + b) / filtered.length;

    return Column(
      children: [
        Row(
          children: [
            _summaryCard('Avg ET₀', '${averageEt0.toStringAsFixed(2)} mm'),
            const SizedBox(width: 12),
            _summaryCard('Avg Temp', '${averageTemp.toStringAsFixed(1)} °C'),
          ],
        ),
        const SizedBox(height: 16),
        _historyTable(),
      ],
    );
  }

  Widget _summaryCard(String label, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: const [BoxShadow(color: Color.fromRGBO(0, 0, 0, 0.04), blurRadius: 8)],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(color: Colors.grey, fontSize: 11)),
            const SizedBox(height: 6),
            Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          ],
        ),
      ),
    );
  }

  Widget _historyTable() {
    final filtered = _filteredRecords;
    if (filtered.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(20),
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: const [BoxShadow(color: Color.fromRGBO(0, 0, 0, 0.04), blurRadius: 8)],
        ),
        child: const Text('No historical snapshots yet.'),
      );
    }

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [BoxShadow(color: Color.fromRGBO(0, 0, 0, 0.04), blurRadius: 8)],
      ),
      child: DataTable(
        columns: const [
          DataColumn(label: Text('Time')),
          DataColumn(label: Text('ET₀')),
          DataColumn(label: Text('Temp')),
          DataColumn(label: Text('Humidity')),
          DataColumn(label: Text('Wind')),
          DataColumn(label: Text('Pressure')),
        ],
        rows: filtered.take(10).map((record) {
          final timeLabel = '${record.timestamp.hour.toString().padLeft(2, '0')}:${record.timestamp.minute.toString().padLeft(2, '0')}';
          return DataRow(cells: [
            DataCell(Text(timeLabel)),
            DataCell(Text(record.todaysEt0.toStringAsFixed(2))),
            DataCell(Text(record.currentTemp.toStringAsFixed(1))),
            DataCell(Text(record.currentHumidity.toStringAsFixed(0))),
            DataCell(Text(record.currentWindSpeed.toStringAsFixed(1))),
            DataCell(Text(record.currentPressure.toStringAsFixed(0))),
          ]);
        }).toList(),
      ),
    );
  }

  Future<void> _exportCsv() async {
    final filtered = _filteredRecords;
    final rows = [
      'timestamp,station,api_source,temperature,humidity,wind_speed,pressure,et0,avg_temp,prediction_total'
    ];
    for (final record in filtered) {
      rows.add(
        '${record.timestamp.toIso8601String()},${record.stationName},${record.apiSource},${record.currentTemp},${record.currentHumidity},${record.currentWindSpeed},${record.currentPressure},${record.todaysEt0},${record.averageTemp},${record.sevenDayPredictionTotal}',
      );
    }
    final csv = rows.join('\n');
    try {
      await downloadCsv('evaporation_history.csv', csv);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Historical CSV exported successfully.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to export historical CSV.')),
        );
      }
    }
  }
}
  