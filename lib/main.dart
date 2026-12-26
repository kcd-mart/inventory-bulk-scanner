import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:inventory_bulk_scanner/home_page.dart';
import 'package:flutter_kit/flutter_kit.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final ThemeData theme = ThemeCreator(
    primaryColor: const Color(0xFF0F3D5E),
  ).create();

  // Lock the app to portrait mode
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  runApp(MyApp(theme: theme));
}

class MyApp extends StatelessWidget {
  final ThemeData theme;

  const MyApp({super.key, required this.theme});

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
