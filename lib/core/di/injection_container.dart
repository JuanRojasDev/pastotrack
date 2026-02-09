import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';
import 'package:hive/hive.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';

import '../../features/pasto/data/datasources/pasto_local_data_source.dart';
import '../../features/pasto/data/datasources/pasto_remote_data_source.dart';
import '../../features/pasto/data/models/pasto_entry_model.dart';
import '../../features/pasto/data/repositories/pasto_repository_impl.dart';
import '../../features/pasto/domain/repositories/pasto_repository.dart';
import '../../features/pasto/domain/usecases/save_pasto_entry.dart';
import '../../features/pasto/domain/usecases/get_pending_entries.dart';
import '../../features/pasto/domain/usecases/get_remote_entries.dart';
import '../../features/pasto/domain/usecases/sync_pasto_entries.dart';
import '../../features/pasto/presentation/bloc/pasto_bloc.dart';
import '../../features/pasto/presentation/cubit/pasto_entries_cubit.dart';
import '../../features/pasto/presentation/cubit/gemini_cubit.dart';
import '../ai/gemini_service.dart';
import '../network/connectivity_service.dart';

final GetIt sl = GetIt.instance;

Future<void> initDependencies(Box<PastoEntryModel> cacheBox) async {
  sl
    ..registerLazySingleton(
      () => ConnectivityService(
        Connectivity(),
        kIsWeb ? null : InternetConnectionChecker.createInstance(),
      ),
    )
    ..registerLazySingleton<PastoLocalDataSource>(
      () => PastoLocalDataSourceImpl(cacheBox),
    )
    ..registerLazySingleton<PastoRemoteDataSource>(
      () => PastoRemoteDataSourceImpl(),
    )
    ..registerLazySingleton<PastoRepository>(
      () => PastoRepositoryImpl(
        localDataSource: sl<PastoLocalDataSource>(),
        remoteDataSource: sl<PastoRemoteDataSource>(),
        connectivityService: sl<ConnectivityService>(),
      ),
    )
    ..registerLazySingleton(() => GeminiService())
    ..registerLazySingleton(() => SavePastoEntry(sl<PastoRepository>()))
    ..registerLazySingleton(() => SyncPastoEntries(sl<PastoRepository>()))
    ..registerLazySingleton(() => GetPendingEntries(sl<PastoRepository>()))
    ..registerLazySingleton(() => GetRemoteEntries(sl<PastoRepository>()))
    ..registerFactory(
      () => PastoBloc(
        savePastoEntry: sl<SavePastoEntry>(),
        syncPastoEntries: sl<SyncPastoEntries>(),
        connectivityService: sl<ConnectivityService>(),
      ),
    );
  sl.registerFactory(
    () => PastoEntriesCubit(sl<GetPendingEntries>(), sl<GetRemoteEntries>()),
  );
  sl.registerFactory(() => GeminiCubit(sl<GeminiService>()));
}
