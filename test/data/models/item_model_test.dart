import 'package:flutter_test/flutter_test.dart';
import 'package:tdd_string_calculator/data/models/item_model.dart';

void main() {
  group('ItemModel', () {
    const testJson = {
      'id': 1,
      'title': 'Test Title',
      'body': 'Test Description',
      'image_url': 'https://example.com/image.jpg',
    };

    const testDatabaseMap = {
      'id': 1,
      'remote_id': 1,
      'title': 'Test Title',
      'description': 'Test Description',
      'image_url': 'https://example.com/image.jpg',
      'created_at': '2024-01-01T00:00:00.000',
      'updated_at': null,
      'is_synced': 1,
    };

    test('should create ItemModel from JSON', () {
      final item = ItemModel.fromJson(testJson);

      expect(item.remoteId, equals(1));
      expect(item.title, equals('Test Title'));
      expect(item.description, equals('Test Description'));
      expect(item.imageUrl, equals('https://example.com/image.jpg'));
    });

    test('should convert ItemModel to JSON', () {
      const item = ItemModel(
        remoteId: 1,
        title: 'Test Title',
        description: 'Test Description',
        imageUrl: 'https://example.com/image.jpg',
      );

      final json = item.toJson();

      expect(json['id'], equals(1));
      expect(json['title'], equals('Test Title'));
      expect(json['body'], equals('Test Description'));
    });

    test('should create ItemModel from database map', () {
      final item = ItemModel.fromDatabase(testDatabaseMap);

      expect(item.id, equals(1));
      expect(item.remoteId, equals(1));
      expect(item.title, equals('Test Title'));
      expect(item.description, equals('Test Description'));
      expect(item.isSynced, isTrue);
    });

    test('should convert ItemModel to database map', () {
      final item = ItemModel(
        id: 1,
        remoteId: 1,
        title: 'Test Title',
        description: 'Test Description',
        isSynced: true,
        createdAt: DateTime(2024, 1, 1),
      );

      final dbMap = item.toDatabase();

      expect(dbMap['id'], equals(1));
      expect(dbMap['remote_id'], equals(1));
      expect(dbMap['title'], equals('Test Title'));
      expect(dbMap['description'], equals('Test Description'));
      expect(dbMap['is_synced'], equals(1));
    });

    test('should create copy with modified fields', () {
      const original = ItemModel(
        id: 1,
        remoteId: 1,
        title: 'Original Title',
        description: 'Original Description',
      );

      final copy = original.copyWith(title: 'New Title');

      expect(copy.title, equals('New Title'));
      expect(copy.description, equals('Original Description'));
      expect(copy.id, equals(1));
    });

    test('should handle empty title in JSON', () {
      final json = {'id': 1};
      final item = ItemModel.fromJson(json);

      expect(item.title, equals(''));
    });

    test('should compare items using equatable', () {
      const item1 = ItemModel(id: 1, title: 'Test');
      const item2 = ItemModel(id: 1, title: 'Test');
      const item3 = ItemModel(id: 2, title: 'Test');

      expect(item1, equals(item2));
      expect(item1, isNot(equals(item3)));
    });
  });
}
