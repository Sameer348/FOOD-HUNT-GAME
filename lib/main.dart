import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'core/palette.dart';
import 'screens/splash_screen.dart';
import 'services/audio.dart';
import 'services/storage.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await Storage.init();
  Audio.instance.init(); // loads in the background; sounds start once ready
  runApp(const AntFeastApp());
}

class AntFeastApp extends StatelessWidget {
  const AntFeastApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Ant Feast',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: AppColors.purple, surface: AppColors.background),
          scaffoldBackgroundColor: AppColors.background,
          useMaterial3: true,
        ),
        home: const SplashScreen(),
      );
}
