import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'package:proximity_app/app.dart';
import 'package:proximity_app/core/di/injection.dart';
import 'package:proximity_app/features/beacon/domain/services/proximity_notifier.dart';
import 'package:proximity_app/firebase_options.dart';

Future<void> main() async {
  // Native plugins (Firebase, notifications) need the engine ready before runApp.
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  initDependencies();
  await sl<ProximityNotifier>().initialize();
  runApp(const ProximityApp());
}
