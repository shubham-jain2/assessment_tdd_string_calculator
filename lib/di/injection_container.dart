import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import 'package:tdd_string_calculator/data/datasources/local/database_helper.dart';
import 'package:tdd_string_calculator/data/datasources/remote/api_client.dart';
import 'package:tdd_string_calculator/data/repositories/item_repository.dart';
import 'package:tdd_string_calculator/presentation/blocs/item_detail/item_detail_bloc.dart';
import 'package:tdd_string_calculator/presentation/blocs/items/items_bloc.dart';

/// Service locator instance
final getIt = GetIt.instance;

/// Initialize all dependencies
Future<void> initDependencies() async {
  // ============ EXTERNAL ============
  getIt.registerLazySingleton<http.Client>(() => http.Client());

  // ============ DATA SOURCES ============
  getIt.registerLazySingleton<ApiClient>(
    () => ApiClient(client: getIt<http.Client>()),
  );

  getIt.registerLazySingleton<DatabaseHelper>(
    () => DatabaseHelper(),
  );

  // ============ REPOSITORIES ============
  getIt.registerLazySingleton<ItemRepository>(
    () => ItemRepository(
      apiClient: getIt<ApiClient>(),
      databaseHelper: getIt<DatabaseHelper>(),
    ),
  );

  // ============ BLOCS ============
  // Using factory so each screen gets a fresh instance
  getIt.registerFactory<ItemsBloc>(
    () => ItemsBloc(repository: getIt<ItemRepository>()),
  );

  getIt.registerFactory<ItemDetailBloc>(
    () => ItemDetailBloc(repository: getIt<ItemRepository>()),
  );
}

/// Reset dependencies (useful for testing)
Future<void> resetDependencies() async {
  await getIt.reset();
}
