import 'package:beacon_scanner_wrapper/beacon_scanner_wrapper.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get_it/get_it.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'package:proximity_app/features/alerts/data/datasources/alert_local_data_source.dart';
import 'package:proximity_app/features/alerts/data/repositories/alert_repository_impl.dart';
import 'package:proximity_app/features/alerts/domain/repositories/alert_repository.dart';
import 'package:proximity_app/features/alerts/domain/usecases/get_alerts.dart';
import 'package:proximity_app/features/alerts/presentation/bloc/alert_bloc.dart';
import 'package:proximity_app/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:proximity_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:proximity_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:proximity_app/features/auth/domain/usecases/auth_usecases.dart';
import 'package:proximity_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:proximity_app/features/beacon/data/repositories/beacon_repository_impl.dart';
import 'package:proximity_app/features/beacon/data/services/local_proximity_notifier.dart';
import 'package:proximity_app/features/beacon/domain/repositories/beacon_repository.dart';
import 'package:proximity_app/features/beacon/domain/services/proximity_notifier.dart';
import 'package:proximity_app/features/beacon/domain/usecases/beacon_usecases.dart';
import 'package:proximity_app/features/beacon/presentation/bloc/beacon_bloc.dart';

/// Service locator: the one place that knows how to build everything.
final sl = GetIt.instance;

void initDependencies() {
  _initAuth();
  _initBeacon();
  _initAlerts();
}

void _initAuth() {
  sl.registerLazySingleton<FirebaseAuth>(() => FirebaseAuth.instance);
  sl.registerLazySingleton<GoogleSignIn>(() => GoogleSignIn.instance);

  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(sl(), sl()),
  );
  sl.registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl(sl()));

  sl.registerLazySingleton(() => WatchAuthState(sl()));
  sl.registerLazySingleton(() => SignInWithGoogle(sl()));
  sl.registerLazySingleton(() => SignInWithApple(sl()));
  sl.registerLazySingleton(() => SignOut(sl()));

  sl.registerFactory(() => AuthBloc(sl(), sl(), sl(), sl()));
}

void _initBeacon() {
  // Swap the scanning library by changing this ONE line.
  sl.registerLazySingleton<BeaconScanner>(DchsBeaconScanner.new);

  sl.registerLazySingleton<BeaconRepository>(() => BeaconRepositoryImpl(sl()));

  sl.registerLazySingleton<ProximityNotifier>(
    () => LocalProximityNotifier(FlutterLocalNotificationsPlugin()),
  );

  sl.registerLazySingleton(() => CheckScanStatus(sl()));
  sl.registerLazySingleton(() => WatchScanStatus(sl()));
  sl.registerLazySingleton(() => RequestScanPermissions(sl()));
  sl.registerLazySingleton(() => WatchNearbyBeacons(sl()));
  sl.registerLazySingleton(() => StopScanning(sl()));

  sl.registerFactory(() => BeaconBloc(sl(), sl(), sl(), sl(), sl(), sl()));
}

void _initAlerts() {
  sl.registerLazySingleton<AlertLocalDataSource>(
    () => AlertLocalDataSourceImpl(rootBundle),
  );
  sl.registerLazySingleton<AlertRepository>(() => AlertRepositoryImpl(sl()));
  sl.registerLazySingleton(() => GetAlerts(sl()));
  sl.registerFactory(() => AlertBloc(sl()));
}