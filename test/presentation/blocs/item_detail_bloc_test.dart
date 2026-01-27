import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:tdd_string_calculator/core/errors/failures.dart';
import 'package:tdd_string_calculator/core/utils/result.dart';
import 'package:tdd_string_calculator/data/models/item_model.dart';
import 'package:tdd_string_calculator/data/repositories/item_repository.dart';
import 'package:tdd_string_calculator/presentation/blocs/item_detail/item_detail_bloc.dart';
import 'package:tdd_string_calculator/presentation/blocs/item_detail/item_detail_event.dart';
import 'package:tdd_string_calculator/presentation/blocs/item_detail/item_detail_state.dart';

class MockItemRepository extends Mock implements ItemRepository {}

class FakeItemModel extends Fake implements ItemModel {}

void main() {
  late ItemDetailBloc bloc;
  late MockItemRepository mockRepository;

  setUpAll(() {
    registerFallbackValue(FakeItemModel());
  });

  setUp(() {
    mockRepository = MockItemRepository();
    bloc = ItemDetailBloc(repository: mockRepository);
  });

  tearDown(() {
    bloc.close();
  });

  const testItem = ItemModel(
    remoteId: 1,
    title: 'Test Item',
    description: 'Test Description',
  );

  group('LoadItemDetail', () {
    blocTest<ItemDetailBloc, ItemDetailState>(
      'emits [loading, success] when item is fetched successfully',
      build: () {
        when(() => mockRepository.fetchItemById(any()))
            .thenAnswer((_) async => const Success(testItem));
        return bloc;
      },
      act: (bloc) => bloc.add(const LoadItemDetail(1)),
      expect: () => [
        const ItemDetailState(status: ItemDetailStatus.loading),
        const ItemDetailState(
          status: ItemDetailStatus.success,
          item: testItem,
        ),
      ],
      verify: (_) {
        verify(() => mockRepository.fetchItemById(1)).called(1);
      },
    );

    blocTest<ItemDetailBloc, ItemDetailState>(
      'emits [loading, failure] when fetching item fails',
      build: () {
        when(() => mockRepository.fetchItemById(any()))
            .thenAnswer((_) async => const Error(ServerFailure('Not found')));
        return bloc;
      },
      act: (bloc) => bloc.add(const LoadItemDetail(999)),
      expect: () => [
        const ItemDetailState(status: ItemDetailStatus.loading),
        const ItemDetailState(
          status: ItemDetailStatus.failure,
          errorMessage: 'Not found',
        ),
      ],
    );
  });

  group('UpdateItem', () {
    const updatedItem = ItemModel(
      remoteId: 1,
      title: 'Updated Title',
      description: 'Updated Description',
    );

    blocTest<ItemDetailBloc, ItemDetailState>(
      'emits [loading, success] when item is updated successfully',
      build: () {
        when(() => mockRepository.updateItem(any(), any()))
            .thenAnswer((_) async => const Success(updatedItem));
        return bloc;
      },
      seed: () => const ItemDetailState(
        status: ItemDetailStatus.success,
        item: testItem,
      ),
      act: (bloc) => bloc.add(const UpdateItem(1, updatedItem)),
      expect: () => [
        const ItemDetailState(
          status: ItemDetailStatus.loading,
          item: testItem,
        ),
        const ItemDetailState(
          status: ItemDetailStatus.success,
          item: updatedItem,
        ),
      ],
    );

    blocTest<ItemDetailBloc, ItemDetailState>(
      'does nothing when no item is loaded',
      build: () => bloc,
      act: (bloc) => bloc.add(const UpdateItem(1, updatedItem)),
      expect: () => [],
    );
  });

  group('DeleteItemDetail', () {
    blocTest<ItemDetailBloc, ItemDetailState>(
      'emits [loading, deleted] when item is deleted successfully',
      build: () {
        when(() => mockRepository.deleteItemRemote(1))
            .thenAnswer((_) async => const Success(null));
        return bloc;
      },
      seed: () => const ItemDetailState(
        status: ItemDetailStatus.success,
        item: testItem,
      ),
      act: (bloc) => bloc.add(const DeleteItemDetail(1)),
      expect: () => [
        const ItemDetailState(
          status: ItemDetailStatus.loading,
          item: testItem,
        ),
        const ItemDetailState(
          status: ItemDetailStatus.deleted,
          item: testItem,
        ),
      ],
    );

    blocTest<ItemDetailBloc, ItemDetailState>(
      'emits [loading, failure] when delete fails',
      build: () {
        when(() => mockRepository.deleteItemRemote(any()))
            .thenAnswer((_) async => const Error(ServerFailure('Delete failed')));
        return bloc;
      },
      act: (bloc) => bloc.add(const DeleteItemDetail(1)),
      expect: () => [
        const ItemDetailState(status: ItemDetailStatus.loading),
        const ItemDetailState(
          status: ItemDetailStatus.failure,
          errorMessage: 'Delete failed',
        ),
      ],
    );
  });

  test('initial state is correct', () {
    expect(bloc.state, equals(const ItemDetailState()));
    expect(bloc.state.status, equals(ItemDetailStatus.initial));
    expect(bloc.state.item, isNull);
    expect(bloc.state.errorMessage, isNull);
  });
}
