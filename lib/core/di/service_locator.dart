
import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:book_finder/core/constants/app_constants.dart';
import 'package:book_finder/core/database/database_helper.dart';
import 'package:book_finder/data/datasources/local/favorite_local_data_source.dart';
import 'package:book_finder/data/datasources/local/settings_local_data_source.dart';
import 'package:book_finder/data/datasources/remote/book_api_service.dart';
import 'package:book_finder/data/interceptors/logging_interceptor.dart';
import 'package:book_finder/domain/repositories/book_repository.dart';
import 'package:book_finder/presentation/viewModels/book_list_viewmodel.dart';
import 'package:book_finder/presentation/viewModels/favorites_viewmodel.dart';
import 'package:book_finder/presentation/viewModels/settings_viewmodel.dart';
import 'package:shared_preferences/shared_preferences.dart';


final sl = GetIt.instance;

Future<void> setupServiceLocator() async {
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton(() => sharedPreferences);

  sl.registerLazySingleton<DatabaseHelper>(() => DatabaseHelper.instance);

  sl.registerLazySingleton(() => SettingsViewModel(sl()));
  sl.registerFactory(() => BookListViewModel(sl()));
  sl.registerFactory(() => FavoritesViewModel(sl()));

  sl.registerLazySingleton<BookRepository>(() => BookRepositoryImpl(
        bookApiService: sl(),
        favoriteLocalDataSource: sl(),
      ));

  sl.registerLazySingleton<BookApiService>(() => BookApiService(sl(), baseUrl: AppConstants.googleBooksBaseUrl));

  sl.registerLazySingleton<SettingsLocalDataSource>(
      () => SettingsLocalDataSourceImpl(sl()));
  
  sl.registerLazySingleton<FavoriteLocalDataSource>(
      () => FavoriteLocalDataSourceImpl(sl()));


  sl.registerLazySingleton(() {
    final dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(milliseconds: 15000),
        receiveTimeout: const Duration(milliseconds: 15000),
      ),
    );
    dio.interceptors.add(LoggingInterceptor());
    return dio;
  });
}