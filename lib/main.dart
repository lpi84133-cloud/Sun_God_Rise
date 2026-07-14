import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'screens/loading_screen.dart';
import 'theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(
    SystemUiMode.immersiveSticky,
  );
  runApp(const SunGodRiseApp());
}

class SunGodRiseApp extends StatelessWidget {
  const SunGodRiseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sun God Rise',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: const LoadingScreen(),
    );
  }
}
