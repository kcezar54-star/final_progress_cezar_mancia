import 'package:flutter/material.dart';
import '../../models/app_settings.dart';

class AlertsTab extends StatefulWidget {
  final List<WeatherAlert> alerts;
  final AlertConfig config;
  final void Function(AlertConfig) onSaveConfig;

  const AlertsTab({
    super.key,
    required this.alerts,
    required this.config,
    required this.onSaveConfig,
  });

  @override
  State<AlertsTab> createState() => _AlertsTabState();
}

class _AlertsTabState extends State<AlertsTab> {
  late String severity;
  late String sensitivity;
  late double criticalThreshold;
  late double moderateThreshold;
  late double normalThreshold;
  late bool emailNotification;
  late bool irrigationEnabled;

  @override
  void initState() {
    super.initState();
    severity = 'All';
    sensitivity = widget.config.sensitivity;
    criticalThreshold = widget.config.criticalEtThreshold;
    moderateThreshold = widget.config.moderateEtThreshold;
    normalThreshold = widget.config.normalEtThreshold;
    emailNotification = widget.config.emailNotification;
    irrigationEnabled = widget.config.irrigationEnabled;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFE8EEF3),
      padding: const EdgeInsets.all(20),
      child: SingleChildScrollView(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            /// LEFT PANEL
            Expanded(
              flex: 2,
              child: _summaryPanel(),
            ),

            const SizedBox(width: 20),

            /// CENTER PANEL
            Expanded(
              flex: 4,
              child: _alertsPanel(),
            ),

            const SizedBox(width: 20),

            /// RIGHT PANEL
            Expanded(
              flex: 3,
              child: Column(
                children: [
                  _configPanel(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryPanel() {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [

            const Text(
              'ALERT SUMMARY OVERVIEW',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            _statusButton(
              Colors.red,
              'CRITICAL',
            ),

            const SizedBox(height: 12),

            _statusButton(
              Colors.orange,
              'WARNING',
            ),

            const SizedBox(height: 12),

            _statusButton(
              Colors.indigo,
              'INFO',
            ),
          ],
        ),
      ),
    );
  }

  Widget _alertsPanel() {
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
              'ACTIVE IRRIGATION & DATA ALERTS',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),

            const SizedBox(height: 20),

            Row(
              children: [

                Expanded(
                  child: DropdownButtonFormField(
                    value: severity,
                    decoration: const InputDecoration(
                      labelText: 'Severity',
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'All',
                        child: Text('All'),
                      ),
                      DropdownMenuItem(
                        value: 'Critical',
                        child: Text('Critical'),
                      ),
                      DropdownMenuItem(
                        value: 'Warning',
                        child: Text('Warning'),
                      ),
                      DropdownMenuItem(
                        value: 'Info',
                        child: Text('Info'),
                      ),
                    ],
                    onChanged: (value) {
                      setState(() {
                        severity = value!;
                      });
                    },
                  ),
                ),

                const SizedBox(width: 10),

                const Expanded(
                  child: TextField(
                    decoration: InputDecoration(
                      labelText: 'Date',
                    ),
                  ),
                ),

                const SizedBox(width: 10),

                const Expanded(
                  child: TextField(
                    decoration: InputDecoration(
                      labelText: 'Field Station',
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 25),
            Builder(builder: (context) {
              final filteredAlerts = widget.alerts.where((alert) {
                if (severity == 'All') return true;
                if (severity == 'Critical') return alert.severity == AlertSeverity.critical;
                if (severity == 'Warning') return alert.severity == AlertSeverity.warning;
                if (severity == 'Info') return alert.severity == AlertSeverity.info;
                return true;
              }).toList();

              if (filteredAlerts.isEmpty) {
                return const Text('No current alerts.', style: TextStyle(color: Colors.grey));
              }

              return Column(
                children: filteredAlerts.map((alert) {
                  final color = alert.severity == AlertSeverity.critical
                      ? Colors.red
                      : alert.severity == AlertSeverity.warning
                          ? Colors.orange
                          : Colors.blue;
                  final icon = alert.severity == AlertSeverity.critical
                      ? Icons.priority_high
                      : alert.severity == AlertSeverity.warning
                          ? Icons.report_problem
                          : Icons.info;
                  return _alertTile(
                    icon: icon,
                    color: color,
                    title: alert.title,
                    subtitle: '${alert.subtitle} · ${alert.action}',
                  );
                }).toList(),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _configPanel() {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [

            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'ALERT CONFIGURATION & SETTINGS',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ),

            const SizedBox(height: 20),

            TextFormField(
              initialValue: criticalThreshold.toStringAsFixed(1),
              decoration: const InputDecoration(
                labelText: 'Critical ET Threshold (mm)',
                hintText: 'e.g., 5.5',
              ),
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              onChanged: (value) {
                final parsed = double.tryParse(value);
                if (parsed != null) {
                  setState(() {
                    criticalThreshold = parsed;
                  });
                }
              },
            ),

            const SizedBox(height: 15),

            TextFormField(
              initialValue: moderateThreshold.toStringAsFixed(1),
              decoration: const InputDecoration(
                labelText: 'Moderate ET Threshold (mm)',
                hintText: 'e.g., 3.5',
              ),
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              onChanged: (value) {
                final parsed = double.tryParse(value);
                if (parsed != null) {
                  setState(() {
                    moderateThreshold = parsed;
                  });
                }
              },
            ),

            const SizedBox(height: 15),

            TextFormField(
              initialValue: normalThreshold.toStringAsFixed(1),
              decoration: const InputDecoration(
                labelText: 'Normal ET Threshold (mm)',
                hintText: 'e.g., 1.5',
              ),
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              onChanged: (value) {
                final parsed = double.tryParse(value);
                if (parsed != null) {
                  setState(() {
                    normalThreshold = parsed;
                  });
                }
              },
            ),

            const SizedBox(height: 15),

            DropdownButtonFormField(
              value: sensitivity,
              decoration: const InputDecoration(
                labelText: 'Anomaly Sensitivity',
              ),
              items: const [
                DropdownMenuItem(
                  value: 'Low',
                  child: Text('Low'),
                ),
                DropdownMenuItem(
                  value: 'Medium',
                  child: Text('Medium'),
                ),
                DropdownMenuItem(
                  value: 'High',
                  child: Text('High'),
                ),
              ],
              onChanged: (value) {
                setState(() {
                  sensitivity = value!;
                });
              },
            ),

            const SizedBox(height: 15),

            CheckboxListTile(
              value: emailNotification,
              onChanged: (value) {
                setState(() {
                  emailNotification = value ?? emailNotification;
                });
              },
              title: const Text(
                'Enable Email Notification',
              ),
              controlAffinity: ListTileControlAffinity.trailing,
            ),

            CheckboxListTile(
              value: irrigationEnabled,
              onChanged: (value) {
                setState(() {
                  irrigationEnabled = value ?? irrigationEnabled;
                });
              },
              title: const Text(
                'Enable Irrigation Actions',
              ),
              controlAffinity: ListTileControlAffinity.trailing,
            ),

            const SizedBox(height: 10),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  final config = widget.config.copyWith(
                    criticalEtThreshold: criticalThreshold,
                    moderateEtThreshold: moderateThreshold,
                    normalEtThreshold: normalThreshold,
                    sensitivity: sensitivity,
                    emailNotification: emailNotification,
                    irrigationEnabled: irrigationEnabled,
                  );
                  widget.onSaveConfig(config);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Alert settings saved.')),
                  );
                },
                child: const Text(
                  'SAVE ALERT CONFIG',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }


  Widget _alertTile({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        border: Border.all(
          color: Colors.blue.shade200,
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [

          Icon(
            icon,
            color: color,
            size: 30,
          ),

          const SizedBox(width: 15),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [

                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),

                Text(subtitle),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusButton(
    Color color,
    String text,
  ) {
    return Container(
      width: double.infinity,
      height: 40,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Center(
        child: Text(
          text,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}