import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tdd_string_calculator/di/injection_container.dart';
import 'package:tdd_string_calculator/presentation/blocs/item_detail/item_detail_bloc.dart';
import 'package:tdd_string_calculator/presentation/blocs/item_detail/item_detail_event.dart';
import 'package:tdd_string_calculator/presentation/blocs/item_detail/item_detail_state.dart';
import 'package:tdd_string_calculator/presentation/widgets/error_widget.dart';
import 'package:tdd_string_calculator/presentation/widgets/loading_widget.dart';

/// Detail screen for a single item
class ItemDetailScreen extends StatelessWidget {
  final int itemId;

  const ItemDetailScreen({
    super.key,
    required this.itemId,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => getIt<ItemDetailBloc>()..add(LoadItemDetail(itemId)),
      child: const ItemDetailView(),
    );
  }
}

class ItemDetailView extends StatelessWidget {
  const ItemDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ItemDetailBloc, ItemDetailState>(
      listener: (context, state) {
        if (state.isDeleted) {
          Navigator.pop(context, true); // Return true to indicate deletion
        }
        if (state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.errorMessage!)),
          );
        }
      },
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(
            title: Text(state.item?.title ?? 'Item Detail'),
            actions: [
              if (state.item != null) ...[
                IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () => _showEditDialog(context),
                ),
                IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () => _confirmDelete(context, state.item!.remoteId ?? 0),
                ),
              ],
            ],
          ),
          body: _buildBody(context, state),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, ItemDetailState state) {
    if (state.isLoading) {
      return const LoadingWidget(message: 'Loading item...');
    }

    if (state.isFailure) {
      return ErrorDisplayWidget(
        message: state.errorMessage ?? 'Failed to load item',
        onRetry: () {
          final bloc = context.read<ItemDetailBloc>();
          if (state.item != null) {
            bloc.add(LoadItemDetail(state.item!.remoteId ?? 0));
          }
        },
      );
    }

    if (state.item == null) {
      return const EmptyStateWidget(
        message: 'Item not found',
        icon: Icons.error_outline,
      );
    }

    final item = state.item!;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Hero image placeholder
          Container(
            height: 200,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Center(
              child: Icon(
                Icons.image,
                size: 64,
                color: Theme.of(context).colorScheme.onPrimaryContainer.withValues(alpha: 0.5),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Title
          Text(
            item.title,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),

          // ID Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.secondaryContainer,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              'ID: ${item.remoteId}',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSecondaryContainer,
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Description
          if (item.description != null && item.description!.isNotEmpty) ...[
            Text(
              'Description',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              item.description!,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 24),
          ],

          // Additional info section
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Additional Information',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(height: 12),
                  _InfoRow(label: 'Remote ID', value: '${item.remoteId ?? 'N/A'}'),
                  _InfoRow(label: 'Local ID', value: '${item.id ?? 'N/A'}'),
                  _InfoRow(label: 'Synced', value: item.isSynced ? 'Yes' : 'No'),
                  if (item.createdAt != null)
                    _InfoRow(label: 'Created', value: item.createdAt!.toString()),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showEditDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Item'),
        content: const Text('Edit functionality - implement during challenge'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, int itemId) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Item'),
        content: const Text('Are you sure you want to delete this item?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(dialogContext);
              context.read<ItemDetailBloc>().add(DeleteItemDetail(itemId));
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(value),
        ],
      ),
    );
  }
}
