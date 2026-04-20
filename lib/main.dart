import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'core/constants/app_constants.dart';
import 'injection.dart';
import 'presentation/providers/qr_provider.dart';
import 'presentation/screens/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock to portrait by default (remove if tablet landscape is needed)
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Configure edge-to-edge status bar
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
  ));

  configureDependencies();

  runApp(const QrGeneratorApp());
}

class QrGeneratorApp extends StatefulWidget {
  const QrGeneratorApp({super.key});

  @override
  State<QrGeneratorApp> createState() => _QrGeneratorAppState();
}

class _QrGeneratorAppState extends State<QrGeneratorApp> {
  ThemeMode _themeMode = ThemeMode.system;

  void _toggleTheme() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.light
          ? ThemeMode.dark
          : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<QrProvider>(
          create: (_) => getIt<QrProvider>(),
        ),
        // ExportProvider is provided locally inside QrResultScreen
        // so it gets its own lifecycle tied to that screen.
      ],
      child: MaterialApp(
        title: 'QR Generator',
        debugShowCheckedModeBanner: false,
        theme: AppConstants.lightTheme,
        darkTheme: AppConstants.darkTheme,
        themeMode: _themeMode,
        home: HomeScreen(onToggleTheme: _toggleTheme),
      ),
    );
  }
}
