import 'package:tdd_string_calculator/core/constants/api_constants.dart';
import 'package:tdd_string_calculator/core/errors/exceptions.dart';
import 'package:tdd_string_calculator/core/errors/failures.dart';
import 'package:tdd_string_calculator/core/utils/result.dart';
import 'package:tdd_string_calculator/data/datasources/local/database_helper.dart';
import 'package:tdd_string_calculator/data/datasources/remote/api_client.dart';
import 'package:tdd_string_calculator/data/models/item_model.dart';

/// Repository for Item operations
/// Handles both remote API and local database operations
class ItemRepository {
  final ApiClient _apiClient;
  final DatabaseHelper _databaseHelper;

  ItemRepository({
    required ApiClient apiClient,
    required DatabaseHelper databaseHelper,
  })  : _apiClient = apiClient,
        _databaseHelper = databaseHelper;

  // ============ REMOTE OPERATIONS ============

  /// Fetch items from API
  Future<Result<List<ItemModel>>> fetchItems() async {
    try {
      final response = await _apiClient.get(ApiConstants.posts);
      final items = (response as List).map((json) => ItemModel.fromJson(json)).toList();
      return Success(items);
    } on ServerException catch (e) {
      return Error(ServerFailure(e.message));
    } on NetworkException catch (e) {
      return Error(NetworkFailure(e.message));
    } catch (e) {
      return Error(ServerFailure(e.toString()));
    }
  }

  /// Fetch single item from API
  Future<Result<ItemModel>> fetchItemById(int id) async {
    try {
      final response = await _apiClient.get('${ApiConstants.posts}/$id');
      final item = ItemModel.fromJson(response);
      return Success(item);
    } on ServerException catch (e) {
      return Error(ServerFailure(e.message));
    } on NetworkException catch (e) {
      return Error(NetworkFailure(e.message));
    } catch (e) {
      return Error(ServerFailure(e.toString()));
    }
  }

  /// Create item via API
  Future<Result<ItemModel>> createItem(ItemModel item) async {
    try {
      final response = await _apiClient.post(ApiConstants.posts, body: item.toJson());
      final createdItem = ItemModel.fromJson(response);
      return Success(createdItem);
    } on ServerException catch (e) {
      return Error(ServerFailure(e.message));
    } on NetworkException catch (e) {
      return Error(NetworkFailure(e.message));
    } catch (e) {
      return Error(ServerFailure(e.toString()));
    }
  }

  /// Update item via API
  Future<Result<ItemModel>> updateItem(int id, ItemModel item) async {
    try {
      final response = await _apiClient.put('${ApiConstants.posts}/$id', body: item.toJson());
      final updatedItem = ItemModel.fromJson(response);
      return Success(updatedItem);
    } on ServerException catch (e) {
      return Error(ServerFailure(e.message));
    } on NetworkException catch (e) {
      return Error(NetworkFailure(e.message));
    } catch (e) {
      return Error(ServerFailure(e.toString()));
    }
  }

  /// Delete item via API
  Future<Result<void>> deleteItemRemote(int id) async {
    try {
      await _apiClient.delete('${ApiConstants.posts}/$id');
      return const Success(null);
    } on ServerException catch (e) {
      return Error(ServerFailure(e.message));
    } on NetworkException catch (e) {
      return Error(NetworkFailure(e.message));
    } catch (e) {
      return Error(ServerFailure(e.toString()));
    }
  }

  // ============ LOCAL DATABASE OPERATIONS ============

  /// Get all items from local database
  Future<Result<List<ItemModel>>> getLocalItems() async {
    try {
      final maps = await _databaseHelper.queryAll('items');
      final items = maps.map((map) => ItemModel.fromDatabase(map)).toList();
      return Success(items);
    } catch (e) {
      return Error(CacheFailure(e.toString()));
    }
  }

  /// Get item by ID from local database
  Future<Result<ItemModel?>> getLocalItemById(int id) async {
    try {
      final map = await _databaseHelper.queryById('items', id);
      if (map == null) return const Success(null);
      return Success(ItemModel.fromDatabase(map));
    } catch (e) {
      return Error(CacheFailure(e.toString()));
    }
  }

  /// Save item to local database
  Future<Result<int>> saveItem(ItemModel item) async {
    try {
      final id = await _databaseHelper.insert('items', item.toDatabase());
      return Success(id);
    } catch (e) {
      return Error(CacheFailure(e.toString()));
    }
  }

  /// Save multiple items to local database
  Future<Result<void>> saveItems(List<ItemModel> items) async {
    try {
      await _databaseHelper.insertBatch(
        'items',
        items.map((item) => item.toDatabase()).toList(),
      );
      return const Success(null);
    } catch (e) {
      return Error(CacheFailure(e.toString()));
    }
  }

  /// Update item in local database
  Future<Result<int>> updateLocalItem(ItemModel item) async {
    try {
      final count = await _databaseHelper.update(
        'items',
        item.toDatabase(),
        where: 'id = ?',
        whereArgs: [item.id],
      );
      return Success(count);
    } catch (e) {
      return Error(CacheFailure(e.toString()));
    }
  }

  /// Delete item from local database
  Future<Result<int>> deleteLocalItem(int id) async {
    try {
      final count = await _databaseHelper.delete(
        'items',
        where: 'id = ?',
        whereArgs: [id],
      );
      return Success(count);
    } catch (e) {
      return Error(CacheFailure(e.toString()));
    }
  }

  /// Clear all local items
  Future<Result<void>> clearLocalItems() async {
    try {
      await _databaseHelper.deleteAll('items');
      return const Success(null);
    } catch (e) {
      return Error(CacheFailure(e.toString()));
    }
  }

  // ============ SYNC OPERATIONS ============

  /// Fetch from API and cache locally
  Future<Result<List<ItemModel>>> fetchAndCacheItems() async {
    final result = await fetchItems();
    if (result.isSuccess) {
      final items = (result as Success<List<ItemModel>>).data;
      await saveItems(items.map((item) => item.copyWith(isSynced: true)).toList());
    }
    return result;
  }
}
