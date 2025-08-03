import 'package:get_it/get_it.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Core
import 'core/network/dio_client.dart';
import 'core/network/network_info.dart';

// Data sources - Isar-based
import 'data/services/isar_database_service.dart';
import 'data/services/m3u_parser_service.dart';
import 'data/services/xtream_codes_service.dart';
import 'data/services/data_loading_service.dart';

// Repositories
import 'data/repositories/playlist_repository_impl.dart';
import 'data/repositories/channel_repository_impl.dart';
import 'data/repositories/epg_repository_impl.dart';
import 'data/repositories/reminder_repository_impl.dart';

// Domain repositories
import 'domain/repositories/playlist_repository.dart';
import 'domain/repositories/channel_repository.dart';
import 'domain/repositories/epg_repository.dart';
import 'domain/repositories/reminder_repository.dart';

// Use cases
import 'domain/usecases/load_playlist_usecase.dart';
import 'domain/usecases/load_playlist_from_url_usecase.dart';
import 'domain/usecases/get_epg_usecase.dart';
import 'domain/usecases/get_epg_by_date_usecase.dart';
import 'domain/usecases/save_epg_programs_usecase.dart';
import 'domain/usecases/manage_reminders_usecase.dart';
import 'domain/usecases/record_program_usecase.dart';
import 'domain/usecases/get_channels_usecase.dart';
import 'domain/usecases/search_channels_usecase.dart';
import 'domain/usecases/get_favorite_channels_usecase.dart';
import 'domain/usecases/update_channel_settings_usecase.dart';

// BLoCs
import 'presentation/blocs/playlist/playlist_bloc.dart';
import 'presentation/blocs/player/player_bloc.dart';
import 'presentation/blocs/epg/epg_bloc.dart';
import 'presentation/blocs/reminder/reminder_bloc.dart';
import 'presentation/blocs/settings/settings_bloc.dart';

// Optimization Services
import 'core/services/performance_monitor_service.dart';
import 'core/services/database_optimization_service.dart';

final GetIt sl = GetIt.instance;

/// Initialize dependency injection
Future<void> init() async {
  // Core
  _initCore();

  // Data sources
  await _initDataSources();

  // Repositories
  _initRepositories();

  // Use cases
  _initUseCases();

  // BLoCs
  _initBlocs();
}

void _initCore() {
  // Network info
  sl.registerLazySingleton<NetworkInfo>(() => NetworkInfoImpl());

  // Dio client
  sl.registerLazySingleton<Dio>(() => DioClient().dio);

  // SharedPreferences
  sl.registerLazySingletonAsync<SharedPreferences>(
    () => SharedPreferences.getInstance(),
  );
}

Future<void> _initDataSources() async {
  // Isar database service - initialize it
  final databaseService = IsarDatabaseService();
  await databaseService.initializeDatabase();
  sl.registerLazySingleton<IsarDatabaseService>(() => databaseService);

  // Parser services
  sl.registerLazySingleton<M3UParserService>(() => M3UParserService());

  // Data loading service
  sl.registerLazySingleton<DataLoadingService>(
    () => DataLoadingService(sl<M3UParserService>(), sl<IsarDatabaseService>()),
  );

  // Optimization Services
  sl.registerLazySingleton<PerformanceMonitorService>(
    () => PerformanceMonitorService(),
  );
  sl.registerLazySingleton<DatabaseOptimizationService>(
    () => DatabaseOptimizationService(),
  );
}

void _initRepositories() {
  // Playlist repository
  sl.registerLazySingleton<PlaylistRepository>(
    () => PlaylistRepositoryImpl(
      sl(), // IsarDatabaseService
      sl(), // M3UParserService
    ),
  );

  // Channel repository
  sl.registerLazySingleton<ChannelRepository>(
    () => ChannelRepositoryImpl(sl()), // IsarDatabaseService
  );

  // EPG repository
  sl.registerLazySingleton<EpgRepository>(
    () => EpgRepositoryImpl(sl()), // IsarDatabaseService
  );

  // Reminder repository
  sl.registerLazySingleton<ReminderRepository>(
    () => ReminderRepositoryImpl(sl()), // IsarDatabaseService
  );
}

void _initUseCases() {
  // Playlist use cases
  sl.registerLazySingleton<LoadPlaylistUseCase>(
    () => LoadPlaylistUseCase(repository: sl()),
  );

  sl.registerLazySingleton<LoadPlaylistFromUrlUseCase>(
    () => LoadPlaylistFromUrlUseCase(repository: sl()),
  );

  // Channel use cases
  sl.registerLazySingleton<GetChannelsUseCase>(
    () => GetChannelsUseCase(repository: sl()),
  );

  sl.registerLazySingleton<SearchChannelsUseCase>(
    () => SearchChannelsUseCase(repository: sl()),
  );

  sl.registerLazySingleton<GetFavoriteChannelsUseCase>(
    () => GetFavoriteChannelsUseCase(repository: sl()),
  );

  sl.registerLazySingleton<UpdateChannelSettingsUseCase>(
    () => UpdateChannelSettingsUseCase(repository: sl()),
  );

  // EPG use cases
  sl.registerLazySingleton<GetEpgUseCase>(
    () => GetEpgUseCase(repository: sl()),
  );

  sl.registerLazySingleton<GetEpgByDateUseCase>(
    () => GetEpgByDateUseCase(repository: sl()),
  );

  sl.registerLazySingleton<SaveEpgProgramsUseCase>(
    () => SaveEpgProgramsUseCase(repository: sl()),
  );

  // Reminder use cases
  sl.registerLazySingleton<ManageRemindersUseCase>(
    () => ManageRemindersUseCase(repository: sl()),
  );

  // Recording use cases
  sl.registerLazySingleton<RecordProgramUseCase>(
    () => RecordProgramUseCase(epgRepository: sl()),
  );
}

void _initBlocs() {
  // Playlist BLoC
  sl.registerFactory(() => PlaylistBloc(loadPlaylist: sl()));

  // Player BLoC
  sl.registerFactory(() => PlayerBloc());

  // EPG BLoC
  sl.registerFactory(() => EpgBloc(getEpg: sl(), manageReminders: sl()));

  // Reminder BLoC
  sl.registerFactory(() => ReminderBloc(manageReminders: sl()));

  // Settings BLoC
  sl.registerFactory(() => SettingsBloc());
}

/// Reset all dependencies (useful for testing)
Future<void> reset() async {
  await sl.reset();
}

/// Get a dependency by type
T get<T extends Object>() => sl<T>();

/// Check if a dependency is registered
bool isRegistered<T extends Object>() => sl.isRegistered<T>();
