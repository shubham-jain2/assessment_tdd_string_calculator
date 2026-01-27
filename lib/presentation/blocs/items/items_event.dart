import 'package:equatable/equatable.dart';

/// Base class for Items events
sealed class ItemsEvent extends Equatable {
  const ItemsEvent();

  @override
  List<Object?> get props => [];
}

/// Event to load items
class LoadItems extends ItemsEvent {
  const LoadItems();
}

/// Event to refresh items
class RefreshItems extends ItemsEvent {
  const RefreshItems();
}

/// Event to load more items (pagination)
class LoadMoreItems extends ItemsEvent {
  const LoadMoreItems();
}

/// Event to search items
class SearchItems extends ItemsEvent {
  final String query;

  const SearchItems(this.query);

  @override
  List<Object?> get props => [query];
}

/// Event to delete an item
class DeleteItem extends ItemsEvent {
  final int id;

  const DeleteItem(this.id);

  @override
  List<Object?> get props => [id];
}
