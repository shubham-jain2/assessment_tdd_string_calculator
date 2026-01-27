import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tdd_string_calculator/core/utils/result.dart';
import 'package:tdd_string_calculator/data/repositories/item_repository.dart';
import 'package:tdd_string_calculator/presentation/blocs/item_detail/item_detail_event.dart';
import 'package:tdd_string_calculator/presentation/blocs/item_detail/item_detail_state.dart';

/// BLoC for managing item detail
class ItemDetailBloc extends Bloc<ItemDetailEvent, ItemDetailState> {
  final ItemRepository _repository;

  ItemDetailBloc({required ItemRepository repository})
      : _repository = repository,
        super(const ItemDetailState()) {
    on<LoadItemDetail>(_onLoadItemDetail);
    on<UpdateItem>(_onUpdateItem);
    on<DeleteItemDetail>(_onDeleteItem);
  }

  Future<void> _onLoadItemDetail(LoadItemDetail event, Emitter<ItemDetailState> emit) async {
    emit(state.copyWith(status: ItemDetailStatus.loading));

    final result = await _repository.fetchItemById(event.id);

    result.fold(
      (failure) => emit(state.copyWith(
        status: ItemDetailStatus.failure,
        errorMessage: failure.message,
      )),
      (item) => emit(state.copyWith(
        status: ItemDetailStatus.success,
        item: item,
      )),
    );
  }

  Future<void> _onUpdateItem(UpdateItem event, Emitter<ItemDetailState> emit) async {
    if (state.item == null) return;

    emit(state.copyWith(status: ItemDetailStatus.loading));

    final result = await _repository.updateItem(event.id, event.item);

    result.fold(
      (failure) => emit(state.copyWith(
        status: ItemDetailStatus.failure,
        errorMessage: failure.message,
      )),
      (item) => emit(state.copyWith(
        status: ItemDetailStatus.success,
        item: item,
      )),
    );
  }

  Future<void> _onDeleteItem(DeleteItemDetail event, Emitter<ItemDetailState> emit) async {
    emit(state.copyWith(status: ItemDetailStatus.loading));

    final result = await _repository.deleteItemRemote(event.id);

    result.fold(
      (failure) => emit(state.copyWith(
        status: ItemDetailStatus.failure,
        errorMessage: failure.message,
      )),
      (_) => emit(state.copyWith(
        status: ItemDetailStatus.deleted,
      )),
    );
  }
}
