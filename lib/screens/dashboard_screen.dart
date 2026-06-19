import 'dart:async';

import 'package:flutter/material.dart';
import '../models/app_settings.dart';
import '../models/historical_record.dart';
import '../models/user_profile.dart';
import '../models/weather_data.dart';
import '../services/alert_engine.dart';
import '../services/history_database.dart';
import '../services/weather_service.dart';
import '../services/user_database.dart';
import 'tabs/overview_tab.dart';
import 'tabs/historical_tab.dart';
import 'tabs/predictions_tab.dart';
import 'tabs/alerts_tab.dart';
import 'tabs/settings_tab.dart';

class DashboardScreen extends StatefulWidget {
  final UserProfile user;

  const DashboardScreen({super.key, required this.user});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late Duration refreshPeriod;

  WeatherData? data;
  bool loading = true;
  String? error;
  AlertConfig alertConfig = AlertConfig();
  late UserSettings userSettings;
  List<WeatherAlert> activeAlerts = [];
  Timer? _refreshTimer;
  late Duration refreshCountdown;

  @override
  void initState() {
    super.initState();
    userSettings = UserSettings(
      apiKey: widget.user.apiKey,
      updateInterval: widget.user.updateInterval,
      predictionModel: widget.user.predictionModel,
      latitude: widget.user.latitude,
      longitude: widget.user.longitude,
    );
    refreshPeriod = _parseRefreshInterval(userSettings.updateInterval);
    refreshCountdown = refreshPeriod;
    load();
  }

  Duration _parseRefreshInterval(String interval) {
    switch (interval) {
      case '5m':
        return const Duration(minutes: 5);
      case '10m':
        return const Duration(minutes: 10);
      case '30m':
        return const Duration(minutes: 30);
      case '1h':
        return const Duration(hours: 1);
      case '2h':
        return const Duration(hours: 2);
      case '3h':
        return const Duration(hours: 3);
      case '4h':
        return const Duration(hours: 4);
      case '5h':
        return const Duration(hours: 5);
      case '6h':
        return const Duration(hours: 6);
      case '7h':
        return const Duration(hours: 7);
      case '8h':
        return const Duration(hours: 8);
      case '9h':
        return const Duration(hours: 9);
      case 'Daily':
        return const Duration(days: 1);
      case 'Weekly':
        return const Duration(days: 7);
      default:
        return const Duration(minutes: 5);
    }
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  void _startRefreshTimer() {
    _refreshTimer?.cancel();
    refreshCountdown = refreshPeriod;
    _refreshTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (loading) return;
      setState(() {
        refreshCountdown = refreshCountdown - const Duration(seconds: 1);
        if (refreshCountdown <= Duration.zero) {
          refreshCountdown = Duration.zero;
          timer.cancel();
          load();
        }
      });
    });
  }

  Future<void> load() async {
    setState(() {
      loading = true;
      error = null;
    });

    try {
      final result = await WeatherService.fetchWeather(userSettings);
      final alerts = AlertEngine.generateAlerts(result, alertConfig);

      await HistoryDatabase.instance.insertRecord(
        HistoricalRecord.fromWeatherData(
          result,
          widget.user.stationName,
          userSettings.latitude,
          userSettings.longitude,
        ),
      );
      setState(() {
        data = result;
        activeAlerts = alerts;
        loading = false;
        refreshCountdown = refreshPeriod;
      });
      _startRefreshTimer();
    } catch (e) {
      setState(() {
        error = e.toString();
        loading = false;
      });
      _refreshTimer?.cancel();
    }
  }

  Future<void> updateSettings(UserSettings newSettings) async {
    setState(() {
      loading = true;
      userSettings = newSettings;
      refreshPeriod = _parseRefreshInterval(newSettings.updateInterval);
      refreshCountdown = refreshPeriod;
    });

    _refreshTimer?.cancel();
    await load();
  }

  void updateAlertConfig(AlertConfig newConfig) {
    if (data == null) return;
    final alerts = AlertEngine.generateAlerts(data!, newConfig);
    setState(() {
      alertConfig = newConfig;
      activeAlerts = alerts;
    });
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 5,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Evaporation Monitor'),
          actions: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Center(
                child: Tooltip(
                  message: 'Profile',
                  child: IconButton(
                    iconSize: 32,
                    icon: const Icon(Icons.account_circle),
                    onPressed: () => _showProfileDialog(context),
                  ),
                ),
              ),
            ),
          ],
          bottom: const TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: 'OVERVIEW'),
              Tab(text: 'HISTORICAL'),
              Tab(text: 'PREDICTIONS'),
              Tab(text: 'ALERTS'),
              Tab(text: 'SETTINGS'),
            ],
          ),
        ),
        body: _buildBody(),
      ),
    );
  }

  void _showProfileDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('User Profile'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 40,
                child: Text(
                  widget.user.name.isNotEmpty ? widget.user.name[0].toUpperCase() : 'U',
                  style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 20),
              _profileInfoRow('Name', widget.user.name),
              const SizedBox(height: 12),
              _profileInfoRow('Email', widget.user.email),
              const SizedBox(height: 12),
              _profileInfoRow('Station', widget.user.stationName),
              const SizedBox(height: 12),
              _profileInfoRow('Location', '${widget.user.latitude}, ${widget.user.longitude}'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('CLOSE'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            onPressed: () async {
              await UserDatabase.instance.clearRememberedCredentials();
              if (context.mounted) {
                Navigator.of(context).pushNamedAndRemoveUntil(
                  '/',
                  (route) => false,
                );
              }
            },
            child: const Text('LOGOUT'),
          ),
        ],
      ),
    );
  }

  Widget _profileInfoRow(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 12,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            color: Colors.black,
          ),
        ),
      ],
    );
  }

  Widget _buildBody() {
    if (loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (error != null) {
      return Center(child: Text('Error: $error'));
    }

    return TabBarView(
      children: [
        OverviewTab(
          data: data!,
          activeAlerts: activeAlerts,
          refreshCountdown: refreshCountdown,
        ),
            const HistoricalTab(),
            PredictionsTab(latitude: userSettings.latitude, longitude: userSettings.longitude),
        AlertsTab(
          alerts: activeAlerts,
          config: alertConfig,
          onSaveConfig: updateAlertConfig,
        ),
        SettingsTab(
          settings: userSettings,
          user: widget.user,
          onSaveSettings: updateSettings,
        ),
      ],
    );
  }
}
