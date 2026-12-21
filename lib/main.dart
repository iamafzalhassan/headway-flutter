import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:headway/app.dart';
import 'package:headway/core/di/injection_container.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await initDependencies();
  runApp(const App());
}
