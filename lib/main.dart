import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'ads/ads.dart';
import 'app.dart';
import 'services/app_services.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await Services.init();
  runApp(const QuizVerseApp());
  Ads.start(); // loads in the background; gameplay never waits for ads
}
