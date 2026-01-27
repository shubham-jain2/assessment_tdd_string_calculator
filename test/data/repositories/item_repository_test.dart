import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tdd_string_calculator/core/errors/exceptions.dart';
import 'package:tdd_string_calculator/core/errors/failures.dart';
import 'package:tdd_string_calculator/core/utils/result.dart';
import 'package:tdd_string_calculator/data/datasources/local/database_helper.dart';
import 'package:tdd_string_calculator/data/datasources/remote/api_client.dart';
import 'package:tdd_string_calculator/data/models/item_model.dart';
import 'package:tdd_string_calculator/data/repositories/item_repository.dart';

// Mock classes
class MockApiClient extends Mock implements ApiClient {}

class MockDatabaseHelper extends Mock implements DatabaseHelper {}

void main() {
  late ItemRepository repository;
  late MockApiClient mockApiClient;
  late MockDatabaseHelper mockDatabaseHelper;

  setUp(() {
    mockApiClient = MockApiClient();
    mockDatabaseHelper = MockDatabaseHelper();
    repository = ItemRepository(
      apiClient: mockApiClient,
      databaseHelper: mockDatabaseHelper,
    );
  });

  group('fetchItems', () {
    final testItemsJson = [
      {'id': 1, 'title': 'Item 1', 'body': 'Description 1'},
      {'id': 2, 'title': 'Item 2', 'body': 'Description 2'},
    ];

    test('should return list of items on success', () async {
      // Arrange
      when(() => mockApiClient.get(any())).thenAnswer((_) async => testItemsJson);

      // Act
      final result = await repository.fetchItems();

      // Assert
      expect(result.isSuccess, isTrue);
      final items = (result as Success<List<ItemModel>>).data;
      expect(items.length, equals(2));
      expect(items[0].title, equals('Item 1'));
      expect(items[1].title, equals('Item 2'));
      verify(() => mockApiClient.get('/posts')).called(1);
    });

    test('should return ServerFailure on ServerException', () async {
      // Arrange
      when(() => mockApiClient.get(any()))
          .thenThrow(ServerException(message: 'Server error'));

      // Act
      final result = await repository.fetchItems();

      // Assert
      expect(result.isError, isTrue);
      final failure = (result as Error).failure;
      expect(failure, isA<ServerFailure>());
      expect(failure.message, equals('Server error'));
    });

    test('should return NetworkFailure on NetworkException', () async {
      // Arrange
      when(() => mockApiClient.get(any()))
          .thenThrow(NetworkException(message: 'No internet'));

      // Act
      final result = await repository.fetchItems();

      // Assert
      expect(result.isError, isTrue);
      final failure = (result as Error).failure;
      expect(failure, isA<NetworkFailure>());
    });
  });

  group('fetchItemById', () {
    final testItemJson = {'id': 1, 'title': 'Item 1', 'body': 'Description 1'};

    test('should return item on success', () async {
      // Arrange
      when(() => mockApiClient.get(any())).thenAnswer((_) async => testItemJson);

      // Act
      final result = await repository.fetchItemById(1);

      // Assert
      expect(result.isSuccess, isTrue);
      final item = (result as Success<ItemModel>).data;
      expect(item.remoteId, equals(1));
      expect(item.title, equals('Item 1'));
      verify(() => mockApiClient.get('/posts/1')).called(1);
    });

    test('should return failure on error', () async {
      // Arrange
      when(() => mockApiClient.get(any()))
          .thenThrow(ServerException(message: 'Not found', statusCode: 404));

      // Act
      final result = await repository.fetchItemById(999);

      // Assert
      expect(result.isError, isTrue);
    });
  });

  group('createItem', () {
    const testItem = ItemModel(title: 'New Item', description: 'New Description');
    final responseJson = {'id': 101, 'title': 'New Item', 'body': 'New Description'};

    test('should return created item on success', () async {
      // Arrange
      when(() => mockApiClient.post(any(), body: any(named: 'body')))
          .thenAnswer((_) async => responseJson);

      // Act
      final result = await repository.createItem(testItem);

      // Assert
      expect(result.isSuccess, isTrue);
      final createdItem = (result as Success<ItemModel>).data;
      expect(createdItem.remoteId, equals(101));
      verify(() => mockApiClient.post('/posts', body: testItem.toJson())).called(1);
    });
  });

  group('getLocalItems', () {
    final testDbMaps = [
      {'id': 1, 'remote_id': 1, 'title': 'Item 1', 'description': 'Desc 1', 'is_synced': 1},
      {'id': 2, 'remote_id': 2, 'title': 'Item 2', 'description': 'Desc 2', 'is_synced': 0},
    ];

    test('should return local items from database', () async {
      // Arrange
      when(() => mockDatabaseHelper.queryAll(any())).thenAnswer((_) async => testDbMaps);

      // Act
      final result = await repository.getLocalItems();

      // Assert
      expect(result.isSuccess, isTrue);
      final items = (result as Success<List<ItemModel>>).data;
      expect(items.length, equals(2));
      expect(items[0].isSynced, isTrue);
      expect(items[1].isSynced, isFalse);
      verify(() => mockDatabaseHelper.queryAll('items')).called(1);
    });

    test('should return CacheFailure on database error', () async {
      // Arrange
      when(() => mockDatabaseHelper.queryAll(any())).thenThrow(Exception('DB Error'));

      // Act
      final result = await repository.getLocalItems();

      // Assert
      expect(result.isError, isTrue);
      final failure = (result as Error).failure;
      expect(failure, isA<CacheFailure>());
    });
  });

  group('saveItem', () {
    const testItem = ItemModel(title: 'Test', description: 'Desc');

    test('should return inserted id on success', () async {
      // Arrange
      when(() => mockDatabaseHelper.insert(any(), any())).thenAnswer((_) async => 1);

      // Act
      final result = await repository.saveItem(testItem);

      // Assert
      expect(result.isSuccess, isTrue);
      expect((result as Success<int>).data, equals(1));
      verify(() => mockDatabaseHelper.insert('items', testItem.toDatabase())).called(1);
    });
  });
}
