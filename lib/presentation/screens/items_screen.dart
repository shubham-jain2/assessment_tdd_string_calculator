import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tdd_string_calculator/data/models/item_model.dart';
import 'package:tdd_string_calculator/di/injection_container.dart';
import 'package:tdd_string_calculator/presentation/blocs/items/items_bloc.dart';
import 'package:tdd_string_calculator/presentation/blocs/items/items_event.dart';
import 'package:tdd_string_calculator/presentation/blocs/items/items_state.dart';
import 'package:tdd_string_calculator/presentation/screens/item_detail_screen.dart';
import 'package:tdd_string_calculator/presentation/widgets/error_widget.dart';
import 'package:tdd_string_calculator/presentation/widgets/item_card.dart';
import 'package:tdd_string_calculator/presentation/widgets/loading_widget.dart';
import 'package:tdd_string_calculator/presentation/widgets/search_bar_widget.dart';

/// Main list screen showing items
class ItemsScreen extends StatelessWidget {
  const ItemsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<ItemsBloc>()..add(const LoadItems()),
      child: const ItemsView(),
    );
  }
}

class ItemsView extends StatelessWidget {
  const ItemsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Items'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => context.read<ItemsBloc>().add(const RefreshItems()),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search bar
          SearchBarWidget(
            hintText: 'Search items...',
            onChanged: (query) => context.read<ItemsBloc>().add(SearchItems(query)),
          ),
          // Items list
          Expanded(
            child: BlocBuilder<ItemsBloc, ItemsState>(
              builder: (context, state) {
                if (state.isLoading) {
                  return const LoadingWidget(message: 'Loading items...');
                }

                if (state.isFailure) {
                  return ErrorDisplayWidget(
                    message: state.errorMessage ?? 'Failed to load items',
                    onRetry: () => context.read<ItemsBloc>().add(const LoadItems()),
                  );
                }

                if (state.filteredItems.isEmpty) {
                  return EmptyStateWidget(
                    message: state.searchQuery.isNotEmpty
                        ? 'No items found for "${state.searchQuery}"'
                        : 'No items available',
                    icon: Icons.inbox_outlined,
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async {
                    context.read<ItemsBloc>().add(const RefreshItems());
                  },
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: state.filteredItems.length,
                    itemBuilder: (context, index) {
                      final item = state.filteredItems[index];
                      return ItemCard(
                        item: item,
                        onTap: () => _navigateToDetail(context, item),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddDialog(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _navigateToDetail(BuildContext context, ItemModel item) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ItemDetailScreen(itemId: item.remoteId ?? 0),
      ),
    );
  }

  void _showAddDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Item'),
        content: const Text('Add item functionality - implement during challenge'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
}
