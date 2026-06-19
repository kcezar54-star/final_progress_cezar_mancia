import 'package:flutter/material.dart';
import '../../models/app_settings.dart';
import '../../models/user_profile.dart';
import '../../services/user_database.dart';
import '../../services/history_database.dart';
import '../../services/report_export.dart';

class SettingsTab extends StatefulWidget {
  final UserSettings settings;
  final UserProfile user;
  final Future<void> Function(UserSettings) onSaveSettings;

  const SettingsTab({
    super.key,
    required this.settings,
    required this.user,
    required this.onSaveSettings,
  });

  @override
  State<SettingsTab> createState() => _SettingsTabState();
}

class _SettingsTabState extends State<SettingsTab> {
  late String updateInterval;
  late String predictionModel;
  late TextEditingController apiKeyController;
  late TextEditingController longitudeController;
  late TextEditingController latitudeController;
  late TextEditingController nameController;
  late TextEditingController emailController;
  late TextEditingController stationController;
  bool _isEditingProfile = false;
  bool _savingProfile = false;

  @override
  void initState() {
    super.initState();
    updateInterval = widget.settings.updateInterval;
    predictionModel = widget.settings.predictionModel;
    apiKeyController = TextEditingController(text: widget.settings.apiKey);
    longitudeController = TextEditingController(text: widget.settings.longitude.toString());
    latitudeController = TextEditingController(text: widget.settings.latitude.toString());
    nameController = TextEditingController(text: widget.user.name);
    emailController = TextEditingController(text: widget.user.email);
    stationController = TextEditingController(text: widget.user.stationName);
  }

  @override
  void dispose() {
    apiKeyController.dispose();
    longitudeController.dispose();
    latitudeController.dispose();
    nameController.dispose();
    emailController.dispose();
    stationController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    setState(() {
      _savingProfile = true;
    });

    try {
      final latitude = double.tryParse(latitudeController.text) ?? widget.user.latitude;
      final longitude = double.tryParse(longitudeController.text) ?? widget.user.longitude;

      final updatedProfile = UserProfile(
        id: widget.user.id,
        name: nameController.text.trim(),
        email: emailController.text.trim(),
        password: widget.user.password,
        stationName: stationController.text.trim(),
        latitude: latitude,
        longitude: longitude,
        predictionModel: widget.user.predictionModel,
        apiKey: widget.user.apiKey,
        updateInterval: widget.user.updateInterval,
        createdAt: widget.user.createdAt,
      );

      await UserDatabase.instance.updateUser(updatedProfile);

      if (mounted) {
        setState(() {
          _isEditingProfile = false;
          _savingProfile = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile updated successfully.')),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _savingProfile = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving profile: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFE8EEF3),
      padding: const EdgeInsets.all(20),
      child: SingleChildScrollView(
        child: Column(
          children: [

            /// TOP SECTION
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                Expanded(
                  child: _profileCard(),
                ),

                const SizedBox(width: 20),

                Expanded(
                  child: _apiCard(),
                ),

                const SizedBox(width: 20),

                Expanded(
                  child: _modelCard(),
                ),
              ],
            ),

            const SizedBox(height: 25),

            /// BOTTOM SECTION
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                Expanded(
                  child: _backupCard(),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _profileCard() {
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
              'ACCOUNT & STATION PROFILE',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: nameController,
                    readOnly: !_isEditingProfile,
                    decoration: InputDecoration(
                      labelText: 'FULL NAME',
                      border: !_isEditingProfile
                          ? const UnderlineInputBorder(
                              borderSide: BorderSide(
                                color: Colors.grey,
                                width: 1.0,
                              ),
                            )
                          : const OutlineInputBorder(),
                      enabledBorder: !_isEditingProfile
                          ? const UnderlineInputBorder(
                              borderSide: BorderSide(
                                color: Colors.grey,
                                width: 1.0,
                              ),
                            )
                          : const OutlineInputBorder(),
                      disabledBorder: const UnderlineInputBorder(
                        borderSide: BorderSide(
                          color: Colors.grey,
                          width: 1.0,
                        ),
                      ),
                    ),
                    style: const TextStyle(
                      color: Colors.black,
                      fontSize: 16,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: emailController,
                    readOnly: true,
                    decoration: const InputDecoration(
                      labelText: 'EMAIL',
                      border: UnderlineInputBorder(
                        borderSide: BorderSide(
                          color: Colors.grey,
                          width: 1.0,
                        ),
                      ),
                      enabledBorder: UnderlineInputBorder(
                        borderSide: BorderSide(
                          color: Colors.grey,
                          width: 1.0,
                        ),
                      ),
                      disabledBorder: UnderlineInputBorder(
                        borderSide: BorderSide(
                          color: Colors.grey,
                          width: 1.0,
                        ),
                      ),
                    ),
                    style: const TextStyle(
                      color: Colors.black,
                      fontSize: 16,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 15),
            TextField(
              controller: stationController,
              readOnly: !_isEditingProfile,
              decoration: InputDecoration(
                labelText: 'STATION NAME',
                border: !_isEditingProfile
                    ? const UnderlineInputBorder(
                        borderSide: BorderSide(
                          color: Colors.grey,
                          width: 1.0,
                        ),
                      )
                    : const OutlineInputBorder(),
                enabledBorder: !_isEditingProfile
                    ? const UnderlineInputBorder(
                        borderSide: BorderSide(
                          color: Colors.grey,
                          width: 1.0,
                        ),
                      )
                    : const OutlineInputBorder(),
                disabledBorder: const UnderlineInputBorder(
                  borderSide: BorderSide(
                    color: Colors.grey,
                    width: 1.0,
                  ),
                ),
              ),
              style: const TextStyle(
                color: Colors.black,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 40),
            const Text(
              'STATION LOCATION',
              style: TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: longitudeController,
                    readOnly: !_isEditingProfile,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: 'LONGITUDE',
                      border: !_isEditingProfile
                          ? const UnderlineInputBorder(
                              borderSide: BorderSide(
                                color: Colors.grey,
                                width: 1.0,
                              ),
                            )
                          : const OutlineInputBorder(),
                      enabledBorder: !_isEditingProfile
                          ? const UnderlineInputBorder(
                              borderSide: BorderSide(
                                color: Colors.grey,
                                width: 1.0,
                              ),
                            )
                          : const OutlineInputBorder(),
                      disabledBorder: const UnderlineInputBorder(
                        borderSide: BorderSide(
                          color: Colors.grey,
                          width: 1.0,
                        ),
                      ),
                    ),
                    style: const TextStyle(
                      color: Colors.black,
                      fontSize: 16,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: latitudeController,
                    readOnly: !_isEditingProfile,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      labelText: 'LATITUDE',
                      border: !_isEditingProfile
                          ? const UnderlineInputBorder(
                              borderSide: BorderSide(
                                color: Colors.grey,
                                width: 1.0,
                              ),
                            )
                          : const OutlineInputBorder(),
                      enabledBorder: !_isEditingProfile
                          ? const UnderlineInputBorder(
                              borderSide: BorderSide(
                                color: Colors.grey,
                                width: 1.0,
                              ),
                            )
                          : const OutlineInputBorder(),
                      disabledBorder: const UnderlineInputBorder(
                        borderSide: BorderSide(
                          color: Colors.grey,
                          width: 1.0,
                        ),
                      ),
                    ),
                    style: const TextStyle(
                      color: Colors.black,
                      fontSize: 16,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            if (!_isEditingProfile)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _isEditingProfile = true;
                    });
                  },
                  child: const Text('EDIT PROFILE'),
                ),
              )
            else
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _savingProfile
                          ? null
                          : _saveProfile,
                      child: _savingProfile
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text('SAVE'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _savingProfile
                          ? null
                          : () {
                        setState(() {
                          _isEditingProfile = false;
                          nameController.text = widget.user.name;
                          stationController.text = widget.user.stationName;
                          latitudeController.text = widget.user.latitude.toString();
                          longitudeController.text = widget.user.longitude.toString();
                        });
                      },
                      child: const Text('CANCEL'),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _apiCard() {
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
              'DATA SOURCES & API CONFIGURATION',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),

            const SizedBox(height: 25),

            TextField(
              controller: apiKeyController,
              decoration: const InputDecoration(
                labelText: 'OPEN WEATHER API KEY',
              ),
            ),

            const SizedBox(height: 20),

            DropdownButtonFormField<String>(
              value: updateInterval,
              decoration: const InputDecoration(
                labelText:
                    'REFRESH DATA INTERVAL',
              ),
              items: const [
                DropdownMenuItem(
                  value: '5m',
                  child: Text('5 minutes'),
                ),
                DropdownMenuItem(
                  value: '10m',
                  child: Text('10 minutes'),
                ),
                DropdownMenuItem(
                  value: '30m',
                  child: Text('30 minutes'),
                ),
                DropdownMenuItem(
                  value: '1h',
                  child: Text('1 hour'),
                ),
                DropdownMenuItem(
                  value: '2h',
                  child: Text('2 hours'),
                ),
                DropdownMenuItem(
                  value: '3h',
                  child: Text('3 hours'),
                ),
                DropdownMenuItem(
                  value: '4h',
                  child: Text('4 hours'),
                ),
                DropdownMenuItem(
                  value: '5h',
                  child: Text('5 hours'),
                ),
                DropdownMenuItem(
                  value: '6h',
                  child: Text('6 hours'),
                ),
                DropdownMenuItem(
                  value: '7h',
                  child: Text('7 hours'),
                ),
                DropdownMenuItem(
                  value: '8h',
                  child: Text('8 hours'),
                ),
                DropdownMenuItem(
                  value: '9h',
                  child: Text('9 hours'),
                ),
                DropdownMenuItem(
                  value: 'Daily',
                  child: Text('Daily'),
                ),
                DropdownMenuItem(
                  value: 'Weekly',
                  child: Text('Weekly'),
                ),
              ],
              onChanged: (value) {
                setState(() {
                  updateInterval = value!;
                });
              },
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  final newSettings = widget.settings.copyWith(
                    updateInterval: updateInterval,
                  );
                  await widget.onSaveSettings(newSettings);
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Refresh interval updated.')),
                    );
                  }
                },
                child: const Text('SAVE REFRESH INTERVAL'),
              ),
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  final newSettings = widget.settings.copyWith(
                    apiKey: apiKeyController.text,
                    updateInterval: updateInterval,
                    predictionModel: predictionModel,
                    longitude: double.tryParse(longitudeController.text) ?? widget.settings.longitude,
                    latitude: double.tryParse(latitudeController.text) ?? widget.settings.latitude,
                  );
                  await widget.onSaveSettings(newSettings);
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Settings saved and weather refreshed.'),
                      ),
                    );
                  }
                },
                child: const Text(
                  'UPDATE API KEY & PREFERENCES',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _modelCard() {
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
              'CALCULATION MODEL & PREDICTION PARAMETERS',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),

            const SizedBox(height: 25),

            DropdownButtonFormField<String>(
              value: predictionModel,
              decoration: const InputDecoration(
                labelText:
                    'DEFAULT PREDICTION MODEL',
              ),
              items: const [
                DropdownMenuItem(
                  value:
                      'FAO-56 Penman-Monteith',
                  child: Text(
                      'FAO-56 Penman-Monteith'),
                ),
                DropdownMenuItem(
                  value:
                      'Hargreaves-Samani',
                  child:
                      Text('Hargreaves-Samani'),
                ),
              ],
              onChanged: (value) {
                setState(() {
                  predictionModel = value!;
                });
              },
            ),

            const SizedBox(height: 20),


            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {},
                child: const Text(
                  'SAVE MODEL PREFERENCES',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _backupCard() {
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
              'DATA BACKUP & DELETION',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),

            const SizedBox(height: 20),

            Row(
              children: [

                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    onPressed: _exportFullBackup,
                    child: const Text(
                      'GENERATE FULL SYSTEM BACKUP (CSV)',
                    ),
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                    ),
                    onPressed: _deleteAllData,
                    child: const Text(
                      'DELETE MY DATA',
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }


  Future<void> _exportFullBackup() async {
    try {
      final historyDb = HistoryDatabase.instance;
      final allRecords = await historyDb.getAllRecords();

      // Build header
      final rows = [
        '=== EVAPORATION MONITORING SYSTEM - FULL BACKUP ===',
        '',
        'USER PROFILE INFORMATION',
        'Name,${widget.user.name}',
        'Email,${widget.user.email}',
        'Station Name,${widget.user.stationName}',
        'Latitude,${widget.user.latitude}',
        'Longitude,${widget.user.longitude}',
        'Prediction Model,${widget.user.predictionModel}',
        'Created At,${widget.user.createdAt.toIso8601String()}',
        '',
        'CURRENT SETTINGS',
        'API Key,${widget.settings.apiKey}',
        'Update Interval,${widget.settings.updateInterval}',
        '',
        'HISTORICAL ET0 DATA',
        'timestamp,station,api_source,temperature,humidity,wind_speed,pressure,et0,avg_temp,prediction_total',
      ];

      for (final record in allRecords) {
        rows.add(
          '${record.timestamp.toIso8601String()},${record.stationName},${record.apiSource},${record.currentTemp},${record.currentHumidity},${record.currentWindSpeed},${record.currentPressure},${record.todaysEt0},${record.averageTemp},${record.sevenDayPredictionTotal}',
        );
      }

      final csv = rows.join('\n');
      final timestamp = DateTime.now().toUtc().toIso8601String().replaceAll(':', '-');
      final fileName = 'evaporation_backup_$timestamp.csv';

      await downloadCsv(fileName, csv);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Full backup saved as $fileName')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to create backup: $e')),
        );
      }
    }
  }

  Future<void> _deleteAllData() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete All Data?'),
        content: const Text(
          'This will permanently delete all historical records and reset your account. '
          'This action cannot be undone. Are you sure?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('CANCEL'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(
              'DELETE ALL',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      // Clear historical data
      await HistoryDatabase.instance.clearHistory();

      // Clear remembered credentials
      await UserDatabase.instance.clearRememberedCredentials();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('All data deleted successfully.')),
        );

        // Navigate back to login
        Future.delayed(const Duration(seconds: 1), () {
          if (mounted) {
            Navigator.of(context).pushNamedAndRemoveUntil(
              '/',
              (route) => false,
            );
          }
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to delete data: $e')),
        );
      }
    }
  }
}