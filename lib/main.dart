import 'package:flutter/material.dart';

import 'app/my_app.dart';
import 'core/locale/locale_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LocaleController.instance.load();
  runApp(const MyApp());
}
