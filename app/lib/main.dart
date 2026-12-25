import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'home_screen.dart';
import 'server.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await loadServerUrl();
  runApp(const MyApp());
  // wake the free server early; errors here don't matter
  http.get(Uri.parse('$serverUrl/health')).ignore();
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.teal),
      home: const HomeScreen(),
    );
  }
}