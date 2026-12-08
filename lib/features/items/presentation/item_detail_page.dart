import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_practice/features/items/domain/item.dart';
import 'package:flutter_practice/features/items/presentation/bullet_list.dart';
import 'package:flutter_practice/features/items/presentation/item_detail_state.dart';
import 'package:flutter_practice/features/items/presentation/item_detail_view_model.dart';

/// Vista de detalle de un ítem: galería de imágenes, información principal, etiquetas,
/// listas de detalles, selector de cantidad, guardado local, favorito, carrito
/// y sección opcional de reseñas/comentarios.
///
/// ⚠️ CAMBIA: muestra solo los campos que pida el enunciado para el detalle.
class ItemDetailPage extends StatefulWidget {
  final ItemDetailViewModel viewModel;
  final int itemId;

  /// 🔌 COMMENTS: constructor opcional para insertar la sección de comentarios sin acoplar
  /// la feature `items` con `comments`; MainPage se encarga de armarlo.
  final Widget Function(int itemId)? commentsBuilder;

  const new({
    super.key,
    required this.viewModel,
    required this.itemId,
    this.commentsBuilder,
  });

  @override
  State<ItemDetailPage> createState() => _ItemDetailPageState();
}

class _ItemDetailPageState extends State<ItemDetailPage> {
  // 🔌 COMMENTS: se instancia una sola vez para evitar recrear el ViewModel de comentarios en cada rebuild.
  late final Widget? _comments = widget.commentsBuilder?.call(widget.itemId);

  @override
  void initState() {
    super.initState();
    widget.viewModel.loadItem(widget.itemId);
  }

  @override
  void dispose() {
    // registerFactory → este ViewModel es solo de esta pantalla: se cierra aquí.
    widget.viewModel.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ItemDetailViewModel, ItemDetailState>(
      bloc: widget.viewModel,
      listenWhen: (previous, current) => current.message != null,
      listener: (context, state) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(state.message!)));
      },
      builder: (context, state) {
        final item = state.item;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Detalle'),
            actions: [
              // 🔌 SAVED: guardado local (SQLite), visible solo si el DI pasó `setSaved`.
              if (item != null && widget.viewModel.canSave)
                IconButton(
                  tooltip: state.isSaved ? 'Quitar de guardados' : 'Guardar',
                  onPressed: widget.viewModel.toggleSaved,
                  icon: Icon(
                    state.isSaved ? Icons.bookmark : Icons.bookmark_border,
                  ),
                ),
              // 🔌 FAVORITES: favorito remoto, visible solo si el DI pasó `setFavorite`.
              if (item != null && widget.viewModel.canFavorite)
                IconButton(
                  tooltip:
                      state.isFavorite ? 'Quitar favorito' : 'Marcar favorito',
                  onPressed: widget.viewModel.toggleFavorite,
                  icon: Icon(
                    state.isFavorite ? Icons.favorite : Icons.favorite_border,
                  ),
                ),
            ],
          ),
          body: _buildBody(context, state),
          // 🔌 CART: barra para añadir al carrito, solo si el DI pasó `addToCartAction`.
          bottomNavigationBar: item == null || !widget.viewModel.canAddToCart
              ? null
              : SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: FilledButton.icon(
                      onPressed: item.isOutOfStock
                          ? null
                          : widget.viewModel.addToCart,
                      icon: const Icon(Icons.add_shopping_cart),
                      label: Text(
                        item.isOutOfStock ? 'Agotado' : 'Agregar al carrito',
                      ),
                    ),
                  ),
                ),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, ItemDetailState state) {
    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    final item = state.item;
    if (item == null) {
      return Center(child: Text(state.errorMessage ?? 'Item no encontrado'));
    }
    return _buildContent(context, item, state);
  }

  Widget _buildContent(BuildContext context, Item item, ItemDetailState state) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final comments = _comments;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _Gallery(urls: item.gallery),
        // 💡 SOLO IMAGE (sin lista `images`): en vez de _Gallery usa
        // ClipRRect(
        //   borderRadius: BorderRadius.circular(16),
        //   child: AspectRatio(
        //     aspectRatio: 1,
        //     child: Image.network(item.image, fit: BoxFit.cover),
        //   ),
        // ),
        // y borra la clase _Gallery de abajo.
        const SizedBox(height: 16),
        Text(
          item.title,
          style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
        ),
        if (item.subtitle.isNotEmpty)
          Text(
            item.subtitle,
            style: textTheme.titleMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        const SizedBox(height: 8),
        Text(
          'S/ ${item.price.toStringAsFixed(2)}',
          style: textTheme.headlineSmall?.copyWith(
            color: colorScheme.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            Chip(label: Text(item.category)),
            Chip(
              avatar: const Icon(Icons.star_rounded, size: 18),
              label: Text('${item.rating}'),
            ),
            Chip(label: Text('Disponibles: ${item.stock}')),
            // Genera un Chip por cada etiqueta disponible.
            for (final tag in item.tags)
              Chip(
                avatar: const Icon(Icons.label_outline, size: 18),
                label: Text(tag),
              ),
          ],
        ),
        const Divider(height: 32),
        Text(item.description, style: textTheme.bodyLarge),
        // Datos provenientes de la subclase `details`.
        // 💡 SIN SUBCLASE: item.author / item.year / item.contributors.
        if (item.details.author.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(
            // ⚠️ CAMBIA: etiqueta según el dominio (Autor, Marca, Director, etc.).
            'Autor: ${item.details.author}'
            '${item.details.year > 0 ? ' (${item.details.year})' : ''}',
            style: textTheme.titleSmall,
          ),
        ],
        // ⚠️ CAMBIA: título de la lista de la raíz ("Ingredientes", "Características"...).
        if (item.highlights.isNotEmpty) ...[
          const SizedBox(height: 16),
          BulletList(title: 'Puntos clave', items: item.highlights),
        ],
        // ⚠️ CAMBIA: título de la lista de `details` ("Colaboradores", "Reparto"...).
        if (item.details.contributors.isNotEmpty) ...[
          const SizedBox(height: 16),
          BulletList(
            title: 'Participantes',
            items: item.details.contributors,
            // 💡 SIN SUBCLASE: items: item.contributors,
          ),
        ],
        const SizedBox(height: 24),
        // 🔌 CART: selector de cantidad (+/-), solo con carrito y stock.
        if (widget.viewModel.canAddToCart && !item.isOutOfStock)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 16,
            children: [
              IconButton.filledTonal(
                onPressed: state.quantity > 1
                    ? widget.viewModel.decrement
                    : null,
                icon: const Icon(Icons.remove),
              ),
              Text('${state.quantity}', style: textTheme.headlineSmall),
              IconButton.filledTonal(
                onPressed: state.quantity < item.stock
                    ? widget.viewModel.increment
                    : null,
                icon: const Icon(Icons.add),
              ),
            ],
          ),
        // 🔌 COMMENTS: sección de comentarios/reseñas al final del scroll.
        if (comments != null) ...[const Divider(height: 48), comments],
      ],
    );
  }
}

/// 💡 SOLO IMAGE: si el item tiene una sola imagen, borra esta clase.
/// Galería deslizable con indicador de página. Recibe la lista de URLs
/// (`item.gallery` nunca está vacía: si no hay `images`, trae la principal).
class _Gallery extends StatefulWidget {
  final List<String> urls;

  const _Gallery({required this.urls});

  @override
  State<_Gallery> createState() => _GalleryState();
}

class _GalleryState extends State<_Gallery> {
  int _page = 0;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      spacing: 8,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: AspectRatio(
            aspectRatio: 1,
            child: PageView.builder(
              itemCount: widget.urls.length,
              onPageChanged: (page) => setState(() => _page = page),
              itemBuilder: (context, index) => Image.network(
                widget.urls[index],
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    const Icon(Icons.image_not_supported_outlined, size: 64),
              ),
            ),
          ),
        ),
        // Puntitos solo si hay más de una imagen.
        if (widget.urls.length > 1)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 6,
            children: [
              for (var i = 0; i < widget.urls.length; i++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: i == _page ? 16 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: i == _page
                        ? colorScheme.primary
                        : colorScheme.outlineVariant,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
            ],
          ),
      ],
    );
  }
}
