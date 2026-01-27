import 'package:equatable/equatable.dart';
import 'package:tdd_string_calculator/data/models/item_model.dart';

/// Base class for ItemDetail events
sealed class ItemDetailEvent extends Equatable {
  const ItemDetailEvent();

  @override
  List<Object?> get props => [];
}

/// Event to load item detail
class LoadItemDetail extends ItemDetailEvent {
  final int id;

  const LoadItemDetail(this.id);

  @override
  List<Object?> get props => [id];
}

/// Event to update item
class UpdateItem extends ItemDetailEvent {
  final int id;
  final ItemModel item;

  const UpdateItem(this.id, this.item);

  @override
  List<Object?> get props => [id, item];
}

/// Event to delete item
class DeleteItemDetail extends ItemDetailEvent {
  final int id;

  const DeleteItemDetail(this.id);

  @override
  List<Object?> get props => [id];
}
