import 'package:equatable/equatable.dart';
import 'package:tdd_string_calculator/data/models/item_model.dart';

/// Status enum for items loading state
enum ItemsStatus { initial, loading, success, failure }

/// State class for Items BLoC
class ItemsState extends Equatable {
  final ItemsStatus status;
  final List<ItemModel> items;
  final List<ItemModel> filteredItems;
  final String searchQuery;
  final String? errorMessage;
  final bool isLoadingMore;
  final bool hasMoreItems;

  const ItemsState({
    this.status = ItemsStatus.initial,
    this.items = const [],
    this.filteredItems = const [],
    this.searchQuery = '',
    this.errorMessage,
    this.isLoadingMore = false,
    this.hasMoreItems = true,
  });

  /// Check if initial loading
  bool get isLoading => status == ItemsStatus.loading;

  /// Check if loaded successfully
  bool get isSuccess => status == ItemsStatus.success;

  /// Check if there was an error
  bool get isFailure => status == ItemsStatus.failure;

  /// Check if items are empty
  bool get isEmpty => items.isEmpty;

  ItemsState copyWith({
    ItemsStatus? status,
    List<ItemModel>? items,
    List<ItemModel>? filteredItems,
    String? searchQuery,
    String? errorMessage,
    bool? isLoadingMore,
    bool? hasMoreItems,
  }) {
    return ItemsState(
      status: status ?? this.status,
      items: items ?? this.items,
      filteredItems: filteredItems ?? this.filteredItems,
      searchQuery: searchQuery ?? this.searchQuery,
      errorMessage: errorMessage,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasMoreItems: hasMoreItems ?? this.hasMoreItems,
    );
  }

  @override
  List<Object?> get props => [
        status,
        items,
        filteredItems,
        searchQuery,
        errorMessage,
        isLoadingMore,
        hasMoreItems,
      ];
}
