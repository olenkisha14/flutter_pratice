import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_practice/features/cart/domain/cart_item.dart';
import 'package:flutter_practice/features/cart/presentation/cart_state.dart';
import 'package:flutter_practice/features/cart/presentation/cart_view_model.dart';

class CartPage extends StatefulWidget {
  final CartViewModel viewModel;

  const new({super.key, required this.viewModel});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  @override
  void initState() {
    super.initState();
    widget.viewModel.loadCart();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartViewModel, CartState>(
      bloc: widget.viewModel,
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(title: const Text('Mi Carrito')), // ⚠️ CAMBIA
          body: switch (state) {
            CartLoading() => const Center(child: CircularProgressIndicator()),
            CartFailure(:final message) => Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 12,
                children: [
                  Text(message),
                  FilledButton.tonal(
                    onPressed: widget.viewModel.loadCart,
                    child: const Text('Reintentar'),
                  ),
                ],
              ),
            ),
            CartSuccess(:final items) when items.isEmpty => const Center(
              child: Text('Aún no agregas productos al carrito'),
            ),
            CartSuccess(:final items) => ListView.separated(
              padding: const EdgeInsets.all(12),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) => _CartItemTile(
                item: items[index],
                viewModel: widget.viewModel,
              ),
            ),
          },
          // Resumen inferior con el monto total a pagar.
          bottomNavigationBar: state is CartSuccess && state.items.isNotEmpty
              ? SafeArea(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      border: Border(
                        top: BorderSide(
                          color: Theme.of(context).colorScheme.outlineVariant,
                        ),
                      ),
                    ),
                    child: Row(
                      children: [
                        Text(
                          'Total a pagar',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const Spacer(),
                        Text(
                          'S/ ${state.total.toStringAsFixed(2)}',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                        ),
                      ],
                    ),
                  ),
                )
              : null,
        );
      },
    );
  }
}

/// Tarjeta de un producto en el carrito con imagen, precio y controles de cantidad.
class _CartItemTile extends StatelessWidget {
  final CartItem item;
  final CartViewModel viewModel;

  const _CartItemTile({required this.item, required this.viewModel});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          spacing: 12,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                item.image,
                width: 64,
                height: 64,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    const SizedBox(width: 64, height: 64),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: textTheme.titleSmall,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text('S/ ${item.price.toStringAsFixed(2)}'),
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => viewModel.decrement(item),
                        icon: const Icon(Icons.remove_circle_outline),
                      ),
                      Text('${item.quantity}', style: textTheme.titleMedium),
                      IconButton(
                        onPressed: () => viewModel.increment(item),
                        icon: const Icon(Icons.add_circle_outline),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: () => viewModel.remove(item),
              icon: const Icon(Icons.delete_outline),
            ),
          ],
        ),
      ),
    );
  }
}
