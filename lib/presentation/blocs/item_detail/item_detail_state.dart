import 'package:equatable/equatable.dart';
import 'package:tdd_string_calculator/data/models/item_model.dart';

/// Status enum for item detail loading state
enum ItemDetailStatus { initial, loading, success, failure, deleted }

/// State class for ItemDetail BLoC
class ItemDetailState extends Equatable {
  final ItemDetailStatus status;
  final ItemModel? item;
  final String? errorMessage;

  const ItemDetailState({
    this.status = ItemDetailStatus.initial,
    this.item,
    this.errorMessage,
  });

  bool get isLoading => status == ItemDetailStatus.loading;
  bool get isSuccess => status == ItemDetailStatus.success;
  bool get isFailure => status == ItemDetailStatus.failure;
  bool get isDeleted => status == ItemDetailStatus.deleted;

  ItemDetailState copyWith({
    ItemDetailStatus? status,
    ItemModel? item,
    String? errorMessage,
  }) {
    return ItemDetailState(
      status: status ?? this.status,
      item: item ?? this.item,
      errorMessage: errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, item, errorMessage];
}
