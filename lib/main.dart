import 'package:flutter/material.dart';
import 'core/services/storage_service.dart';
import 'features/auth/login_screen.dart';
import 'features/dashboard/dashboard_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Finance Tracker',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const EntryPoint(),
    );
  }
}

class EntryPoint extends StatefulWidget {
  const EntryPoint({super.key});

  @override
  State<EntryPoint> createState() => _EntryPointState();
}

class _EntryPointState extends State<EntryPoint> {
  final storage = StorageService();
  String? username;

  @override
  void initState() {
    super.initState();
    loadUser();
  }

  void loadUser() async {
    final user = await storage.loadUser();
    setState(() => username = user);
  }

  @override
  Widget build(BuildContext context) {
    if (username == null) return const LoginScreen();
    return DashboardScreen(username: username!);
  }
}
