import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tdd_string_calculator/core/errors/failures.dart';
import 'package:tdd_string_calculator/core/utils/result.dart';
import 'package:tdd_string_calculator/data/models/item_model.dart';
import 'package:tdd_string_calculator/data/repositories/item_repository.dart';
import 'package:tdd_string_calculator/presentation/blocs/items/items_bloc.dart';
import 'package:tdd_string_calculator/presentation/blocs/items/items_event.dart';
import 'package:tdd_string_calculator/presentation/blocs/items/items_state.dart';

class MockItemRepository extends Mock implements ItemRepository {}

void main() {
  late ItemsBloc bloc;
  late MockItemRepository mockRepository;

  setUp(() {
    mockRepository = MockItemRepository();
    bloc = ItemsBloc(repository: mockRepository);
  });

  tearDown(() {
    bloc.close();
  });

  final testItems = [
    const ItemModel(remoteId: 1, title: 'Item 1', description: 'Desc 1'),
    const ItemModel(remoteId: 2, title: 'Item 2', description: 'Desc 2'),
    const ItemModel(remoteId: 3, title: 'Another Thing', description: 'Desc 3'),
  ];

  group('LoadItems', () {
    blocTest<ItemsBloc, ItemsState>(
      'emits [loading, success] when items are fetched successfully',
      build: () {
        when(() => mockRepository.fetchItems())
            .thenAnswer((_) async => Success(testItems));
        return bloc;
      },
      act: (bloc) => bloc.add(const LoadItems()),
      expect: () => [
        const ItemsState(status: ItemsStatus.loading),
        ItemsState(
          status: ItemsStatus.success,
          items: testItems,
          filteredItems: testItems,
        ),
      ],
      verify: (_) {
        verify(() => mockRepository.fetchItems()).called(1);
      },
    );

    blocTest<ItemsBloc, ItemsState>(
      'emits [loading, failure] when fetching items fails',
      build: () {
        when(() => mockRepository.fetchItems())
            .thenAnswer((_) async => const Error(ServerFailure('Server error')));
        return bloc;
      },
      act: (bloc) => bloc.add(const LoadItems()),
      expect: () => [
        const ItemsState(status: ItemsStatus.loading),
        const ItemsState(
          status: ItemsStatus.failure,
          errorMessage: 'Server error',
        ),
      ],
    );
  });

  group('SearchItems', () {
    blocTest<ItemsBloc, ItemsState>(
      'filters items based on search query',
      build: () => bloc,
      seed: () => ItemsState(
        status: ItemsStatus.success,
        items: testItems,
        filteredItems: testItems,
      ),
      act: (bloc) => bloc.add(const SearchItems('Item')),
      expect: () => [
        ItemsState(
          status: ItemsStatus.success,
          items: testItems,
          filteredItems: [testItems[0], testItems[1]], // Only 'Item 1' and 'Item 2'
          searchQuery: 'Item',
        ),
      ],
    );

    blocTest<ItemsBloc, ItemsState>(
      'shows all items when search query is empty',
      build: () => bloc,
      seed: () => ItemsState(
        status: ItemsStatus.success,
        items: testItems,
        filteredItems: [testItems[0]],
        searchQuery: 'Item 1',
      ),
      act: (bloc) => bloc.add(const SearchItems('')),
      expect: () => [
        ItemsState(
          status: ItemsStatus.success,
          items: testItems,
          filteredItems: testItems,
          searchQuery: '',
        ),
      ],
    );

    blocTest<ItemsBloc, ItemsState>(
      'searches in both title and description',
      build: () => bloc,
      seed: () => ItemsState(
        status: ItemsStatus.success,
        items: testItems,
        filteredItems: testItems,
      ),
      act: (bloc) => bloc.add(const SearchItems('Desc 1')),
      expect: () => [
        ItemsState(
          status: ItemsStatus.success,
          items: testItems,
          filteredItems: [testItems[0]], // Only item with 'Desc 1'
          searchQuery: 'Desc 1',
        ),
      ],
    );
  });

  group('RefreshItems', () {
    blocTest<ItemsBloc, ItemsState>(
      'refreshes items and maintains search filter',
      build: () {
        when(() => mockRepository.fetchItems())
            .thenAnswer((_) async => Success(testItems));
        return bloc;
      },
      seed: () => ItemsState(
        status: ItemsStatus.success,
        items: [testItems[0]],
        filteredItems: [testItems[0]],
        searchQuery: 'Item',
      ),
      act: (bloc) => bloc.add(const RefreshItems()),
      expect: () => [
        ItemsState(
          status: ItemsStatus.success,
          items: testItems,
          filteredItems: [testItems[0], testItems[1]], // Filtered by 'Item'
          searchQuery: 'Item',
        ),
      ],
    );
  });

  group('DeleteItem', () {
    blocTest<ItemsBloc, ItemsState>(
      'removes item from list on successful delete',
      build: () {
        when(() => mockRepository.deleteItemRemote(any()))
            .thenAnswer((_) async => const Success(null));
        return bloc;
      },
      seed: () => ItemsState(
        status: ItemsStatus.success,
        items: testItems,
        filteredItems: testItems,
      ),
      act: (bloc) => bloc.add(const DeleteItem(1)),
      expect: () => [
        ItemsState(
          status: ItemsStatus.success,
          items: [testItems[1], testItems[2]], // Item 1 removed
          filteredItems: [testItems[1], testItems[2]],
        ),
      ],
    );

    blocTest<ItemsBloc, ItemsState>(
      'shows error message when delete fails',
      build: () {
        when(() => mockRepository.deleteItemRemote(any()))
            .thenAnswer((_) async => const Error(ServerFailure('Delete failed')));
        return bloc;
      },
      seed: () => ItemsState(
        status: ItemsStatus.success,
        items: testItems,
        filteredItems: testItems,
      ),
      act: (bloc) => bloc.add(const DeleteItem(1)),
      expect: () => [
        ItemsState(
          status: ItemsStatus.success,
          items: testItems,
          filteredItems: testItems,
          errorMessage: 'Delete failed',
        ),
      ],
    );
  });

  test('initial state is correct', () {
    expect(bloc.state, equals(const ItemsState()));
    expect(bloc.state.status, equals(ItemsStatus.initial));
    expect(bloc.state.items, isEmpty);
    expect(bloc.state.filteredItems, isEmpty);
    expect(bloc.state.searchQuery, isEmpty);
  });
}
