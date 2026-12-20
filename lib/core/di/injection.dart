import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'package:proximity_app/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:proximity_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:proximity_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:proximity_app/features/auth/domain/usecases/auth_usecases.dart';
import 'package:proximity_app/features/auth/presentation/bloc/auth_bloc.dart';

/// Service locator: the one place that knows how to build everything.
final sl = GetIt.instance;

void initDependencies() {
  // External (third-party)
  sl.registerLazySingleton<FirebaseAuth>(() => FirebaseAuth.instance);
  sl.registerLazySingleton<GoogleSignIn>(() => GoogleSignIn.instance);

  // Data
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(sl(), sl()),
  );
  sl.registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl(sl()));

  // Domain
  sl.registerLazySingleton(() => WatchAuthState(sl()));
  sl.registerLazySingleton(() => SignInWithGoogle(sl()));
  sl.registerLazySingleton(() => SignInWithApple(sl()));
  sl.registerLazySingleton(() => SignOut(sl()));

  // Presentation
  sl.registerFactory(() => AuthBloc(sl(), sl(), sl(), sl()));
}
