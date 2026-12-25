import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:inventory_bulk_scanner/homepage.dart';
import 'package:flutterkit/flutterkit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock the app to portrait mode
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  MyApp({super.key});

  final ThemeData theme = ThemeCreator(
    primaryColor: const Color(0xFF0F3D5E),
  ).create();

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'KCD Scanner',
      theme: theme,
      home: const HomePage(title: "KCD Scanner"),
    );
  }
}
