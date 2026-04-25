import 'package:auricapri_games_common/auricapri_games_common.dart';
import 'package:flutter/material.dart';

import 'ds/app_theme.dart';
import 'screens/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ConsentService.load();
  runApp(const GamePianoTapApp());
}

class GamePianoTapApp extends StatelessWidget {
  const GamePianoTapApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Piano Tap',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(),
      home: const SplashScreen(),
    );
  }
}
