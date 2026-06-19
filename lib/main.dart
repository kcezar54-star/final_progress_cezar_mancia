import 'package:flutter/material.dart';
import 'screens/dashboard_screen.dart';
import 'screens/login_screen.dart';
import 'services/user_database.dart';
import 'models/user_profile.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const EvaporationApp());
}

class EvaporationApp extends StatefulWidget {
  const EvaporationApp({super.key});

  @override
  State<EvaporationApp> createState() => _EvaporationAppState();
}

class _EvaporationAppState extends State<EvaporationApp> {
  late final Future<UserProfile?> _initialUser;

  @override
  void initState() {
    super.initState();
    _initialUser = _loadRememberedUser();
  }

  Future<UserProfile?> _loadRememberedUser() async {
    final creds = await UserDatabase.instance.loadRememberedCredentials();
    if (creds == null) return null;

    final user = await UserDatabase.instance.loginUser(
      creds['email']!,
      creds['password']!,
    );
    if (user == null) {
      await UserDatabase.instance.clearRememberedCredentials();
    }
    return user;
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: FutureBuilder<UserProfile?>(
        future: _initialUser,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          if (snapshot.hasData && snapshot.data != null) {
            return DashboardScreen(user: snapshot.data!);
          }

          return const LoginScreen();
        },
      ),
    );
  }
}
