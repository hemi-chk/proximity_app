import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'package:proximity_app/app.dart';
import 'package:proximity_app/core/di/injection.dart';
import 'package:proximity_app/firebase_options.dart';

Future<void> main() async {
  // Native plugins (Firebase) need the engine ready before runApp.
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  initDependencies();
  runApp(const ProximityApp());
}
