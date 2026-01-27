import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tdd_string_calculator/core/utils/result.dart';
import 'package:tdd_string_calculator/data/models/item_model.dart';
import 'package:tdd_string_calculator/data/repositories/item_repository.dart';
import 'package:tdd_string_calculator/presentation/blocs/items/items_event.dart';
import 'package:tdd_string_calculator/presentation/blocs/items/items_state.dart';

/// BLoC for managing items list
class ItemsBloc extends Bloc<ItemsEvent, ItemsState> {
  final ItemRepository _repository;

  ItemsBloc({required ItemRepository repository})
      : _repository = repository,
        super(const ItemsState()) {
    on<LoadItems>(_onLoadItems);
    on<RefreshItems>(_onRefreshItems);
    on<LoadMoreItems>(_onLoadMoreItems);
    on<SearchItems>(_onSearchItems);
    on<DeleteItem>(_onDeleteItem);
  }

  Future<void> _onLoadItems(LoadItems event, Emitter<ItemsState> emit) async {
    emit(state.copyWith(status: ItemsStatus.loading));

    final result = await _repository.fetchItems();

    result.fold(
      (failure) => emit(state.copyWith(
        status: ItemsStatus.failure,
        errorMessage: failure.message,
      )),
      (items) => emit(state.copyWith(
        status: ItemsStatus.success,
        items: items,
        filteredItems: items,
      )),
    );
  }

  Future<void> _onRefreshItems(RefreshItems event, Emitter<ItemsState> emit) async {
    final result = await _repository.fetchItems();

    result.fold(
      (failure) => emit(state.copyWith(errorMessage: failure.message)),
      (items) => emit(state.copyWith(
        items: items,
        filteredItems: _filterItems(items, state.searchQuery),
      )),
    );
  }

  Future<void> _onLoadMoreItems(LoadMoreItems event, Emitter<ItemsState> emit) async {
    if (state.isLoadingMore || !state.hasMoreItems) return;

    emit(state.copyWith(isLoadingMore: true));

    // Simulate pagination - modify based on actual API
    await Future.delayed(const Duration(milliseconds: 500));

    emit(state.copyWith(
      isLoadingMore: false,
      hasMoreItems: false, // Update based on API response
    ));
  }

  void _onSearchItems(SearchItems event, Emitter<ItemsState> emit) {
    final filteredItems = _filterItems(state.items, event.query);
    emit(state.copyWith(
      searchQuery: event.query,
      filteredItems: filteredItems,
    ));
  }

  Future<void> _onDeleteItem(DeleteItem event, Emitter<ItemsState> emit) async {
    final result = await _repository.deleteItemRemote(event.id);

    result.fold(
      (failure) => emit(state.copyWith(errorMessage: failure.message)),
      (_) {
        final updatedItems = state.items.where((item) => item.remoteId != event.id).toList();
        emit(state.copyWith(
          items: updatedItems,
          filteredItems: _filterItems(updatedItems, state.searchQuery),
        ));
      },
    );
  }

  List<ItemModel> _filterItems(List<ItemModel> items, String query) {
    if (query.isEmpty) return items;
    return items
        .where((item) =>
            item.title.toLowerCase().contains(query.toLowerCase()) ||
            (item.description?.toLowerCase().contains(query.toLowerCase()) ?? false))
        .toList();
  }
}
